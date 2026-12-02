# 숫자 야구 게임 (Number Baseball Game)

C언어와 x86 인라인 어셈블리(MASM 문법)를 결합한 콘솔 기반 숫자 야구 게임이다. 한 학기 동안 배운 레지스터, 배열 접근, 비교, 조건부 분기 및 반복 명령어를 실제 프로그램의 판단 과정에 활용하기 위해 제작하였다.

## 1. 프로그램 소개

컴퓨터가 1~9 사이의 서로 다른 정수 3개를 무작위로 생성한다. 사용자는 한 줄에 정수 3개를 공백으로 구분하여 입력하고, Strike와 Ball의 개수를 참고하여 정답을 맞힌다.

| 판정 | 조건 |
| --- | --- |
| Strike | 숫자와 위치가 모두 일치 |
| Ball | 숫자는 일치하지만 위치가 다름 |
| OUT | 일치하는 숫자가 없음 |
| 3 Strike | 정답을 맞혀 게임 종료 |

## 2. 개발 환경 및 실행 방법

- Visual Studio / MSVC
- 32비트(x86 또는 Win32) 콘솔 응용 프로그램
- C언어 및 `__asm` 인라인 어셈블리
- 별도의 ASM 파일이나 Irvine32 라이브러리 불필요

C 소스 파일을 프로젝트에 추가하고 플랫폼을 x86으로 설정한다. `Ctrl + Shift + B`로 빌드한 뒤 `Ctrl + F5`로 실행한다. MSVC의 x64 환경에서는 `__asm` 인라인 어셈블리를 지원하지 않는다.

## 3. 주요 기능

| C언어 | 인라인 어셈블리 |
| --- | --- |
| `srand`, `rand`로 중복 없는 정답 생성 | `LEA`로 두 배열의 시작 주소 저장 |
| `fgets`, `strtol`로 한 줄 입력 및 검증 | `MOV`, `CMP`, `JE`로 숫자와 위치 비교 |
| 범위, 개수, 중복 검사 및 시도 횟수 관리 | `INC`, `CMP`, `JL`, `JMP`로 판정 및 반복 |
| 결과 출력과 게임 종료 | Strike와 Ball 개수를 C 변수에 저장 |

## 4. 핵심 어셈블리 코드

```asm
lea esi, answer
lea edi, guess
mov eax, 0
mov ebx, 0
mov ecx, 0

OuterLoop:
    mov edx, [esi + ecx * 4]
    cmp edx, [edi + ecx * 4]
    je StrikeFound
```

`ESI`와 `EDI`에 배열 주소를 저장하고, `ECX`를 인덱스로 사용한다. MSVC x86에서 `int`는 4바이트이므로 인덱스에 4를 곱하여 각 원소에 접근한다. 같은 위치의 숫자가 일치하면 Strike로 판정하고, 일치하지 않으면 입력 배열의 다른 위치를 검사하여 Ball 여부를 판단한다.

| 레지스터 | 역할 |
| --- | --- |
| EAX | Strike 개수 |
| EBX | Ball 개수 |
| ECX | 배열 인덱스 (0~2) |
| EDX | 현재 비교할 정답 숫자 |
| ESI | 정답 배열의 시작 주소 |
| EDI | 입력 배열의 시작 주소 |

세 원소에 대한 판정이 끝나면 `mov strike, eax`와 `mov ball, ebx`로 결과를 C언어 변수에 저장한다.

## 5. 잘못된 입력에 대한 처리

| 입력 예시 | 처리 |
| --- | --- |
| `2 3 3` | 중복 숫자 오류 |
| `0 3 4` | 허용 범위 오류 |
| `1 2 3 4 5` | 정수 개수 초과 오류 |
| `1 2` | 정수 개수 부족 오류 |
| `1 A 3` | 정수가 아닌 문자 입력 오류 |

`fgets`로 한 줄을 읽고 `strtol`로 정수 세 개를 검사한다. 입력이 너무 길면 남은 문자를 제거하고, 세 정수 뒤에 공백 외의 문자가 있거나 범위가 잘못되면 오류 메시지를 출력한다. 중복도 별도로 검사한다. 오류 발생 시 `continue`로 다시 입력받기 때문에 시도 횟수는 증가하지 않으며 Strike, Ball, OUT도 출력되지 않는다.

## 6. 실행 예시

정답이 `4 3 8`이라고 가정한 예시이다.

```text
Enter three numbers: 1 2 3 4 5
Invalid input. Enter exactly three integers (1-9).

Enter three numbers: 4 8 3
1 Strike, 2 Ball

Enter three numbers: 4 3 8
3 Strike, 0 Ball

Congratulations!
Attempts: 2
```

실제 정답은 실행할 때마다 난수로 생성되며, 같은 정답이 다시 나올 수도 있다. 잘못된 입력은 시도 횟수에서 제외된다.

## 7. 개발 과정

ChatGPT를 활용해 프로그램 주제와 초기 코드를 선정하고, 외부 MASM 파일 방식에서 인라인 어셈블리 방식으로 변경하였다. 이후 Visual Studio에서 실제 실행 결과를 확인하고, 한 줄 입력 검증 및 오류 처리를 개선하였다.

이번 프로그램은 실행 속도 향상보다는 C언어와 어셈블리어의 결합 방식, 레지스터 활용 및 명령어를 통한 판단 과정의 이해를 목적으로 한다.

## 8. 전체 소스 코드

C언어와 MASM 문법의 인라인 어셈블리를 하나의 파일에 작성한 전체 코드이다. Visual Studio의 x86 환경에서 `main.c`로 저장하여 빌드할 수 있다.

```c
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
```
