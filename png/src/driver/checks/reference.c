#include <spng.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv)
{
    if (argc != 2) return 1;
    FILE *input = fopen(argv[1], "rb");
    if (!input) return 1;

    spng_ctx *ctx = spng_ctx_new(0);
    unsigned char *pixels = NULL;
    size_t size = 0;
    int status = 1;
    if (ctx &&
        !spng_set_png_file(ctx, input) &&
        !spng_decoded_image_size(ctx, SPNG_FMT_RGBA8, &size)) {
        pixels = malloc(size);
        if (pixels &&
            !spng_decode_image(ctx, pixels, size, SPNG_FMT_RGBA8, SPNG_DECODE_TRNS) &&
            !spng_decode_chunks(ctx) &&
            fwrite(pixels, 1, size, stdout) == size) {
            status = 0;
        }
    }
    free(pixels);
    if (ctx) spng_ctx_free(ctx);
    fclose(input);
    return status;
}
