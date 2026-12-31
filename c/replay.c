/* Feed recorded inputs to the generated controller and print its answers.
   replay params.txt inputs.txt > outputs.txt */
#include <stdio.h>
#include "irrigation_step.h"

int main(int argc, char **argv)
{
    struct0_T p; float s[2] = {5.0f, 0.0f}, v[9], *q = (float *)&p; int i, n = (int)(sizeof p / sizeof(float)); FILE *f;
    if (argc < 3 || !(f = fopen(argv[1], "r"))) return 1;
    for (i = 0; i < n; i++) if (fscanf(f, "%f", q + i) != 1) return 2;
    fclose(f); if (!(f = fopen(argv[2], "r"))) return 3;
    while (fscanf(f, "%f%f%f%f%f%f%f%f%f", v, v+1, v+2, v+3, v+4, v+5, v+6, v+7, v+8) == 9) {
        float w = irrigation_step(s, v[0], v[1] > 0, v[2], v[3], v + 4, v[6] > 0, v[7], v[8], &p);
        printf("%.9g %.9g %.9g\n", w, s[0], s[1]);
    }
    return fclose(f);
}
