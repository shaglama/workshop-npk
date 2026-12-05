/* Pixel oracle for the rows harness. Read one generated PNG on stdin. */
#include <stdio.h>
#include <stdlib.h>
#include <spng.h>

int main(void)
{
    spng_ctx *ctx = spng_ctx_new(0);
    if (!ctx) return 1;
    size_t size = 0;
    int err = spng_set_png_file(ctx, stdin);
    if (!err) err = spng_decoded_image_size(ctx, SPNG_FMT_RGBA8, &size);
    unsigned char *out = NULL;
    if (!err) {
        out = malloc(size);
        if (!out) err = SPNG_EMEM;
    }
    if (!err) err = spng_decode_image(ctx, out, size, SPNG_FMT_RGBA8, SPNG_DECODE_TRNS);
    if (err) fprintf(stderr, "libspng: %s\n", spng_strerror(err));
    int ok = !err && fwrite(out, 1, size, stdout) == size;
    free(out);
    spng_ctx_free(ctx);
    return ok ? 0 : 1;
}
