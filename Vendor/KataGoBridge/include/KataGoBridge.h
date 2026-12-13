#ifndef KATAGO_BRIDGE_H
#define KATAGO_BRIDGE_H

#include <stdbool.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct KataGoEngineHandle KataGoEngineHandle;

KataGoEngineHandle* _Nullable katago_create_engine(
    const char* _Nonnull model_path,
    int num_threads,
    char* _Nullable err_buf,
    int err_buf_len
);

void katago_destroy_engine(KataGoEngineHandle* _Nullable handle);

/// Returns: 0 = normal move (out_x, out_y), 1 = PASS, 2 = RESIGN, -1 = error.
int katago_genmove(
    KataGoEngineHandle* _Nonnull handle,
    int board_size,
    double komi,
    const int* _Nullable setup_x,
    const int* _Nullable setup_y,
    const int* _Nullable setup_color,
    int setup_count,
    const int* _Nullable history_x,
    const int* _Nullable history_y,
    const int* _Nullable history_color,
    int history_count,
    int gen_color,
    int max_visits,
    int max_playouts,
    double max_time_seconds,
    double temp_early,
    double temp_late,
    int* _Nonnull out_x,
    int* _Nonnull out_y,
    char* _Nullable err_buf,
    int err_buf_len
);

/// Analyzes dead stones, computes expected lead (positive = White lead, negative = Black lead),
/// and optionally generates up to `max_continuation_moves` alternating continuation moves.
/// dead_x/dead_y hold up to `dead_capacity` dead stone coordinates (actual count written to `out_dead_count`).
/// cont_x/cont_y/cont_color hold up to `max_continuation_moves` moves (actual count written to `out_cont_count`).
/// Returns 0 on success, -1 on error.
int katago_analyze_and_continue(
    KataGoEngineHandle* _Nonnull handle,
    int board_size,
    double komi,
    const int* _Nullable setup_x,
    const int* _Nullable setup_y,
    const int* _Nullable setup_color,
    int setup_count,
    const int* _Nullable history_x,
    const int* _Nullable history_y,
    const int* _Nullable history_color,
    int history_count,
    int next_color,
    int analysis_visits,
    int max_continuation_moves,
    double* _Nonnull out_white_lead,
    int* _Nullable dead_x,
    int* _Nullable dead_y,
    int dead_capacity,
    int* _Nonnull out_dead_count,
    int* _Nullable cont_x,
    int* _Nullable cont_y,
    int* _Nullable cont_color,
    int* _Nonnull out_cont_count,
    char* _Nullable err_buf,
    int err_buf_len
);

#ifdef __cplusplus
}
#endif

#endif
