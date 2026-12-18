#include <stdio.h>

int main(int argc, char *argv[]) {
    double weight, reps, one_rm;

    /* Get the two numbers */
    if (argc == 3) {
        /* typed after the program name like: ./onerm 60 12 */
        if (sscanf(argv[1], "%lf", &weight) != 1 || sscanf(argv[2], "%lf", &reps) != 1) {
            fprintf(stderr, "Error: weight and reps must be numbers.\n");
            return 1;
        }
    } else {
        /* nothing typed so ask the user */
        printf("Weight you lifted (kg): ");
        scanf("%lf", &weight);
        printf("Reps you completed: ");
        scanf("%lf", &reps);
    }

    /* Check the numbers make sense */
    if (!(weight > 0 && weight <= 1000)) {
        fprintf(stderr, "Error: weight must be more than 0 and at most 1000.\n");
        return 2;
    }
    if (!(reps >= 1 && reps <= 30) || reps != (int)reps) {
        fprintf(stderr, "Error: reps must be a whole number from 1 to 30.\n");
        return 2;
    }

    /* Epley formula (one rep is already your max) */
    if (reps == 1) {
        one_rm = weight;
    } else {
        one_rm = weight * (1 + reps / 30);
    }

    printf("%g kg x %g reps -> estimated 1RM: %.1f kg\n", weight, reps, one_rm);
    return 0;
}