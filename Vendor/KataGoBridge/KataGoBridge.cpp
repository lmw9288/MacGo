#include "include/KataGoBridge.h"

#include "core/config_parser.h"
#include "core/global.h"
#include "core/logger.h"
#include "core/rand.h"
#include "game/board.h"
#include "game/boardhistory.h"
#include "game/rules.h"
#include "neuralnet/nneval.h"
#include "program/setup.h"
#include "search/asyncbot.h"
#include "search/timecontrols.h"

#include <cstring>
#include <memory>
#include <mutex>
#include <sstream>
#include <string>

struct KataGoEngineHandle {
    std::mutex mutex;
    Logger logger;
    ConfigParser cfg;
    NNEvaluator* nnEval = nullptr;
    SearchParams baseParams;
    std::unique_ptr<AsyncBot> bot;

    KataGoEngineHandle()
        : logger(nullptr, false, false, false, false) {}

    ~KataGoEngineHandle() {
        bot.reset();
        if (nnEval != nullptr) {
            delete nnEval;
            nnEval = nullptr;
        }
    }
};

static void writeError(char* err_buf, int err_buf_len, const std::string& msg) {
    if (err_buf != nullptr && err_buf_len > 0) {
        std::strncpy(err_buf, msg.c_str(), static_cast<size_t>(err_buf_len - 1));
        err_buf[err_buf_len - 1] = '\0';
    }
}

static std::once_flag g_boardInitOnce;

KataGoEngineHandle* katago_create_engine(
    const char* model_path,
    int num_threads,
    char* err_buf,
    int err_buf_len
) {
    if (model_path == nullptr) {
        writeError(err_buf, err_buf_len, "model_path is null");
        return nullptr;
    }

    try {
        std::call_once(g_boardInitOnce, []() {
            Board::initHash();
            ScoreValue::initTables();
        });

        auto handle = std::make_unique<KataGoEngineHandle>();
        int threads = num_threads > 0 ? num_threads : 2;
        std::ostringstream cfgText;
        cfgText << "numSearchThreads = " << threads << "\n"
                << "nnMaxBatchSize = " << (threads * 2) << "\n"
                << "nnCacheSizePowerOfTwo = 16\n"
                << "nnMutexPoolSizePowerOfTwo = 12\n"
                << "maxVisits = 24\n"
                << "lagBuffer = 0.0\n"
                << "ponderingEnabled = false\n";

        std::istringstream cfgStream(cfgText.str());
        handle->cfg.initialize(cfgStream);
        Setup::initializeSession(handle->cfg);

        Rand seedRand;
        handle->nnEval = Setup::initializeNNEvaluator(
            std::string("ios-katago"),
            std::string(model_path),
            std::string(""),
            handle->cfg,
            handle->logger,
            seedRand,
            threads,
            19,
            19,
            threads * 2,
            false,
            true,
            Setup::SETUP_FOR_GTP
        );

        handle->baseParams = Setup::loadSingleParams(handle->cfg, Setup::SETUP_FOR_GTP);
        handle->bot = std::make_unique<AsyncBot>(
            handle->baseParams,
            handle->nnEval,
            &handle->logger,
            std::string("ios-katago-seed")
        );

        return handle.release();
    } catch (const std::exception& e) {
        writeError(err_buf, err_buf_len, e.what());
        return nullptr;
    } catch (...) {
        writeError(err_buf, err_buf_len, "Unknown C++ exception initializing KataGo");
        return nullptr;
    }
}

void katago_destroy_engine(KataGoEngineHandle* handle) {
    delete handle;
}

int katago_genmove(
    KataGoEngineHandle* handle,
    int board_size,
    double komi,
    const int* setup_x,
    const int* setup_y,
    const int* setup_color,
    int setup_count,
    const int* history_x,
    const int* history_y,
    const int* history_color,
    int history_count,
    int gen_color,
    int max_visits,
    int max_playouts,
    double max_time_seconds,
    double temp_early,
    double temp_late,
    int* out_x,
    int* out_y,
    char* err_buf,
    int err_buf_len
) {
    if (handle == nullptr || handle->bot == nullptr) {
        writeError(err_buf, err_buf_len, "KataGo handle is null");
        return -1;
    }

    try {
        std::lock_guard<std::mutex> lock(handle->mutex);

        Rules rules = Rules::getTrompTaylorish();
        rules.komi = static_cast<float>(komi);

        Board board(board_size, board_size);
        if (setup_count > 0 && setup_x != nullptr && setup_y != nullptr && setup_color != nullptr) {
            for (int i = 0; i < setup_count; ++i) {
                int sx = setup_x[i];
                int sy = setup_y[i];
                if (sx >= 0 && sx < board_size && sy >= 0 && sy < board_size) {
                    Player pla = (setup_color[i] == 2) ? P_WHITE : P_BLACK;
                    Loc loc = Location::getLoc(sx, sy, board_size);
                    board.setStone(loc, pla);
                }
            }
        }

        Player nextPla = (gen_color == 2) ? P_WHITE : P_BLACK;
        if (history_count > 0 && history_color != nullptr) {
            nextPla = (history_color[0] == 2) ? P_WHITE : P_BLACK;
        }

        BoardHistory hist(board, nextPla, rules, 0);
        if (history_count > 0 && history_x != nullptr && history_y != nullptr && history_color != nullptr) {
            for (int i = 0; i < history_count; ++i) {
                Player pla = (history_color[i] == 2) ? P_WHITE : P_BLACK;
                int hx = history_x[i];
                int hy = history_y[i];
                Loc loc = (hx < 0 || hy < 0)
                    ? Board::PASS_LOC
                    : Location::getLoc(hx, hy, board_size);
                if (hist.isLegal(board, loc, pla)) {
                    hist.makeBoardMoveAssumeLegal(board, loc, pla, nullptr);
                }
            }
        }

        Player targetPla = (gen_color == 2) ? P_WHITE : P_BLACK;

        SearchParams params = handle->baseParams;
        if (max_visits > 0) params.maxVisits = max_visits;
        if (max_playouts > 0) params.maxPlayouts = max_playouts;
        if (max_time_seconds > 0) params.maxTime = max_time_seconds;
        params.chosenMoveTemperatureEarly = temp_early;
        params.chosenMoveTemperature = temp_late;

        handle->bot->setParams(params);
        handle->bot->setPosition(targetPla, board, hist);

        Loc moveLoc = handle->bot->genMoveSynchronous(targetPla, TimeControls());
        if (moveLoc == Board::NULL_LOC) {
            writeError(err_buf, err_buf_len, "KataGo returned NULL_LOC");
            return -1;
        }
        if (moveLoc == Board::PASS_LOC) {
            *out_x = -1;
            *out_y = -1;
            return 1;
        }

        *out_x = Location::getX(moveLoc, board_size);
        *out_y = Location::getY(moveLoc, board_size);
        return 0;
    } catch (const std::exception& e) {
        writeError(err_buf, err_buf_len, e.what());
        return -1;
    } catch (...) {
        writeError(err_buf, err_buf_len, "Unknown C++ exception in katago_genmove");
        return -1;
    }
}
