#ifndef ONIX_STDARG_H
#define ONIX_STDARG_H

typedef char *va_list;
#define va_start(ptr, arg) (ptr = (va_list)&arg + 4)
#define va_arg(ptr, t) (*(t *)((ptr += 4) - 4))
#define va_end(ptr) (ptr = (void *)0)

#endif