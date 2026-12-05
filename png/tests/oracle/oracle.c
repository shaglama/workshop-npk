/* libspng v0.7.4 reference decoder. Emit raw RGBA8 only after IEND. */
#include <spng.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv)
{
    if (argc != 2) {
        fprintf(stderr, "usage: %s input.png\n", argv[0]);
        return 2;
    }
    FILE *input = fopen(argv[1], "rb");
    if (!input) {
        perror(argv[1]);
        return 2;
    }

    spng_ctx *ctx = spng_ctx_new(0);
    unsigned char *pixels = NULL;
    size_t size = 0;
    int err = ctx ? spng_set_png_file(ctx, input) : SPNG_EMEM;
    if (!err) err = spng_decoded_image_size(ctx, SPNG_FMT_RGBA8, &size);
    if (!err) {
        pixels = malloc(size);
        if (!pixels) err = SPNG_EMEM;
    }
    if (!err) err = spng_decode_image(ctx, pixels, size, SPNG_FMT_RGBA8, SPNG_DECODE_TRNS);
    if (!err) err = spng_decode_chunks(ctx);

    int status = 0;
    if (err) {
        fprintf(stderr, "%s: libspng %d: %s\n", argv[1], err, spng_strerror(err));
        status = (ferror(input) || err == SPNG_EMEM || err == SPNG_EZLIB_INIT ||
                  err == SPNG_IO_ERROR || err == SPNG_EIO) ? 2 : 1;
    } else if (fwrite(pixels, 1, size, stdout) != size || fflush(stdout) == EOF) {
        perror("write RGBA8");
        status = 2;
    }
    free(pixels);
    spng_ctx_free(ctx);
    fclose(input);
    return status;
}
