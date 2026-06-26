#include "stdarg.h"
#include "string.h"
#include "types.h"

char *strcpy(char *dest, const char *src);
char *strcat(char *dest, const char *src);
size_t strlen(const char *s);
int strcmp(const char *s1, const char *s2);
char *strchr(const char *s, int c);
char *strrchr(const char *s, int c);

void *memcpy(void *dest, const void *src, size_t n);
int memcmp(const void *s1, const void *s2, size_t n);
void *memchr(const void *s, int c, size_t n);
void *memset(void *s, int c, size_t n);

const char message[] = "hello kernel!!!";
char buf[1024];

void kernel_init()
{
    char *p = nullptr;
    p = strcpy(buf, message);
    int res = strlen(message);
    res = sizeof(message);
    res = strcmp(buf, message);
    p = strcat(buf, message);
    res = strlen(buf);
    res = strcmp(buf, message);
    p = strchr(message, 'l');
    p = strrchr(message, 'l');

    p = memset(buf, 0, sizeof(buf));
    res = memcmp(buf, message, strlen(message));
    p = memcpy(buf, message, strlen(message));
    res = memcmp(buf, message, strlen(message));
    p = memchr(message, 'l', strlen(message));
}