#define _CRT_SECURE_NO_WARNINGS

#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <string.h>
#include <ctype.h>

int main(void)
{
    int answer[3];
    int guess[3];

    int strike;
    int ball;
    int count = 0;
    int i;
    char line[128];
    char* p, * end;
    long value;
    int ch;

    // 랜덤한 숫자 생성
    srand((unsigned int)time(NULL));

    do {
        for (i = 0; i < 3; i++) {
            answer[i] = rand() % 9 + 1;
        }
    } while (answer[0] == answer[1] ||
        answer[0] == answer[2] ||
        answer[1] == answer[2]);

    printf("============================\n");
    printf("    NUMBER BASEBALL GAME\n");
    printf("============================\n");
    printf("Guess three different numbers (1-9).\n\n");

    while (1)
    {
        printf("Enter three numbers: ");
        fflush(stdout);

        // 한 줄 전체 입력 및 너무 긴 입력 제거
        if (fgets(line, sizeof(line), stdin) == NULL)
            break;

        if (strchr(line, '\n') == NULL && !feof(stdin)) {
            while ((ch = getchar()) != '\n' && ch != EOF) {
            }
            printf("Invalid input. Enter exactly three integers (1-9).\n\n");
            continue;
        }

        // 공백으로 구분된 1~9 정수 세 개만 허용
        p = line;
        for (i = 0; i < 3; i++) {
            value = strtol(p, &end, 10);
            if (end == p || value < 1 || value > 9 ||
                (*end != '\0' && !isspace((unsigned char)*end)))
                break;
            guess[i] = (int)value;
            p = end;
        }

        // 세 정수 뒤에는 공백 이외의 문자가 없어야 함
        while (isspace((unsigned char)*p))
            p++;

        if (i != 3 || *p != '\0') {
            printf("Invalid input. Enter exactly three integers (1-9).\n\n");
            continue;
        }

        // 중복 숫자 확인
        if (guess[0] == guess[1] ||
            guess[0] == guess[2] ||
            guess[1] == guess[2])
        {
            printf("Numbers must be different.\n\n");
            continue;
        }

        count++;

        // 인라인 어셈블리
        __asm
        {
            lea esi, answer
            lea edi, guess

            mov eax, 0
            mov ebx, 0
            mov ecx, 0

            OuterLoop:
            mov edx, [esi + ecx * 4]

                cmp edx, [edi + ecx * 4]
                je StrikeFound

                cmp edx, [edi]
                je BallFound

                cmp edx, [edi + 4]
                je BallFound

                cmp edx, [edi + 8]
                je BallFound

                jmp NextNumber

                StrikeFound :
            inc eax
                jmp NextNumber

                BallFound :
            inc ebx

                NextNumber :
            inc ecx
                cmp ecx, 3
                jl OuterLoop

                mov strike, eax
                mov ball, ebx
        }

        // 결과 출력
        if (strike == 0 && ball == 0)
        {
            printf("OUT!\n\n");
        }
        else
        {
            printf("%d Strike, %d Ball\n\n",
                strike, ball);
        }

        if (strike == 3)
        {
            printf("Congratulations!\n");
            printf("Attempts: %d\n", count);
            break;
        }
    }

    return 0;
}
