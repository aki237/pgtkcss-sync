CC      = gcc
CFLAGS  = -O2 -Wall -fPIC $(shell pkg-config --cflags gtk+-3.0)
LDFLAGS = -shared $(shell pkg-config --libs gtk+-3.0)
TARGET  = pgtkcss.so

all: $(TARGET)

$(TARGET): pgtkcss.c
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $<

clean:
	rm -f $(TARGET)

.PHONY: all clean
