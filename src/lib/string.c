#include "string.h"
#include "types.h"

char *strcpy(char *dest, const char *src)
{
    char *p = dest;
    while (*src != '\0')
        *p++ = *src++;
    *p = '\0';
    return dest;
}

char *strcat(char *dest, const char *src)
{
    char *p = dest;
    while (*p != '\0')
        p++;
    while (*src != '\0')
        *p++ = *src++;
    *p = '\0';
    return dest;
}

size_t strlen(const char *s)
{
    size_t len = 0;
    while (*s != '\0')
    {
        len++;
        s++;
    }
    return len;
}

int strcmp(const char *s1, const char *s2)
{
    while (*s1 == *s2 && *s1 != '\0' && *s2 != '\0')
    {
        s1++;
        s2++;
    }
    return *s1 - *s2;
}

char *strchr(const char *s, int c)
{
    char *p = (char *)s;
    while (*p != '\0')
    {
        if (*p == c)
            return p;
        p++;
    }
    return nullptr;
}

char *strrchr(const char *s, int c)
{
    char *p = (char *)s;
    char *last = nullptr;
    while (*p != '\0')
    {
        if (*p == c)
            last = p;
        p++;
    }
    return last;
}

void *memcpy(void *dest, const void *src, size_t n)
{
    char *p1 = (char *)dest;
    char *p2 = (char *)src;
    while (n)
    {
        *p1++ = *p2++;
        n--;
    }
    *p1 = '\0';
    return dest;
}

int memcmp(const void *s1, const void *s2, size_t n)
{
    char *p1 = (char *)s1;
    char *p2 = (char *)s2;
    while (n && *p1 != '\0' && *p2 != '\0')
    {
        p1++;
        p2++;
        n--;
    }
    if (!n)
        return 0;
    return *p1 - *p2;
}

void *memchr(const void *s, int c, size_t n)
{
    char *p = (char *)s;
    while (n)
    {
        if (*p == c)
           return (void *)p;
        p++;
        n--;
    }
    return nullptr;
}

void *memset(void *s, int c, size_t n)
{
    char *p = (char *)s;
    while (n)
    {
        *p++ = c;
        n--;
    }
    *p = '\0';
    return s;
}