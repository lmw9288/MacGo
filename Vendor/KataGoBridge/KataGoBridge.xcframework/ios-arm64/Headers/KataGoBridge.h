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

#ifdef __cplusplus
}
#endif

#endif
