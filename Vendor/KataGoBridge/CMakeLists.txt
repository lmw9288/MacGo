cmake_minimum_required(VERSION 3.18.2)
project(KataGoBridge LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 14)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(KATAGO_CPP "/Users/aa/.gemini/antigravity/scratch/katago-src/cpp")
set(EIGEN3_DIR "/opt/homebrew/include/eigen3")

add_library(KataGoBridge STATIC
  ${CMAKE_CURRENT_SOURCE_DIR}/KataGoBridge.cpp
  ${KATAGO_CPP}/core/global.cpp
  ${KATAGO_CPP}/core/base64.cpp
  ${KATAGO_CPP}/core/bsearch.cpp
  ${KATAGO_CPP}/core/commandloop.cpp
  ${KATAGO_CPP}/core/config_parser.cpp
  ${KATAGO_CPP}/core/datetime.cpp
  ${KATAGO_CPP}/core/elo.cpp
  ${KATAGO_CPP}/core/fancymath.cpp
  ${KATAGO_CPP}/core/fileutils.cpp
  ${KATAGO_CPP}/core/hash.cpp
  ${KATAGO_CPP}/core/logger.cpp
  ${KATAGO_CPP}/core/mainargs.cpp
  ${KATAGO_CPP}/core/makedir.cpp
  ${KATAGO_CPP}/core/md5.cpp
  ${KATAGO_CPP}/core/multithread.cpp
  ${KATAGO_CPP}/core/parallel.cpp
  ${KATAGO_CPP}/core/rand.cpp
  ${KATAGO_CPP}/core/rand_helpers.cpp
  ${KATAGO_CPP}/core/sha2.cpp
  ${KATAGO_CPP}/core/test.cpp
  ${KATAGO_CPP}/core/threadsafecounter.cpp
  ${KATAGO_CPP}/core/threadsafequeue.cpp
  ${KATAGO_CPP}/core/threadtest.cpp
  ${KATAGO_CPP}/core/timer.cpp
  ${KATAGO_CPP}/game/board.cpp
  ${KATAGO_CPP}/game/rules.cpp
  ${KATAGO_CPP}/game/boardhistory.cpp
  ${KATAGO_CPP}/game/graphhash.cpp
  ${KATAGO_CPP}/dataio/sgf.cpp
  ${KATAGO_CPP}/dataio/numpywrite.cpp
  ${KATAGO_CPP}/dataio/poswriter.cpp
  ${KATAGO_CPP}/dataio/trainingwrite.cpp
  ${KATAGO_CPP}/dataio/loadmodel.cpp
  ${KATAGO_CPP}/dataio/homedata.cpp
  ${KATAGO_CPP}/dataio/files.cpp
  ${KATAGO_CPP}/neuralnet/nninputs.cpp
  ${KATAGO_CPP}/neuralnet/sgfmetadata.cpp
  ${KATAGO_CPP}/neuralnet/modelversion.cpp
  ${KATAGO_CPP}/neuralnet/nneval.cpp
  ${KATAGO_CPP}/neuralnet/desc.cpp
  ${KATAGO_CPP}/neuralnet/eigenbackend.cpp
  ${KATAGO_CPP}/book/book.cpp
  ${KATAGO_CPP}/book/bookcssjs.cpp
  ${KATAGO_CPP}/search/timecontrols.cpp
  ${KATAGO_CPP}/search/searchparams.cpp
  ${KATAGO_CPP}/search/mutexpool.cpp
  ${KATAGO_CPP}/search/search.cpp
  ${KATAGO_CPP}/search/searchnode.cpp
  ${KATAGO_CPP}/search/searchresults.cpp
  ${KATAGO_CPP}/search/searchhelpers.cpp
  ${KATAGO_CPP}/search/searchexplorehelpers.cpp
  ${KATAGO_CPP}/search/searchmirror.cpp
  ${KATAGO_CPP}/search/searchmultithreadhelpers.cpp
  ${KATAGO_CPP}/search/searchnnhelpers.cpp
  ${KATAGO_CPP}/search/searchtimehelpers.cpp
  ${KATAGO_CPP}/search/searchupdatehelpers.cpp
  ${KATAGO_CPP}/search/asyncbot.cpp
  ${KATAGO_CPP}/search/distributiontable.cpp
  ${KATAGO_CPP}/search/localpattern.cpp
  ${KATAGO_CPP}/search/searchnodetable.cpp
  ${KATAGO_CPP}/search/subtreevaluebiastable.cpp
  ${KATAGO_CPP}/search/patternbonustable.cpp
  ${KATAGO_CPP}/search/analysisdata.cpp
  ${KATAGO_CPP}/search/reportedsearchvalues.cpp
  ${KATAGO_CPP}/program/gtpconfig.cpp
  ${KATAGO_CPP}/program/setup.cpp
  ${KATAGO_CPP}/program/playutils.cpp
  ${KATAGO_CPP}/program/playsettings.cpp
  ${KATAGO_CPP}/program/play.cpp
  ${KATAGO_CPP}/program/selfplaymanager.cpp
)

target_compile_definitions(KataGoBridge PRIVATE
  USE_EIGEN_BACKEND
  NO_GIT_REVISION
  NO_LIBZIP
)

target_include_directories(KataGoBridge PRIVATE
  ${CMAKE_CURRENT_SOURCE_DIR}/include
  ${KATAGO_CPP}
  ${KATAGO_CPP}/external
  ${KATAGO_CPP}/external/tclap-1.2.2/include
  ${KATAGO_CPP}/external/filesystem-1.5.8/include
  ${EIGEN3_DIR}
)

target_compile_options(KataGoBridge PRIVATE
  -O3
  -Wno-deprecated-declarations
)
