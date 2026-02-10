EXE= postfix
GCC= gcc
FLAGS1= -m32 -g
FLAGS2= -c
OBJ= postfix.o 

all: bin/postfix

obj/postfix.o:
	$(GCC) $(FLAGS1) $(FLAGS2) -o obj/$(OBJ) src/postfix.s
obj/main.o: obj/postfix.o
	$(GCC) $(FLAGS1) $(FLAGS2) -o obj/main.o src/main.c
bin/postfix: obj/main.o
	$(GCC) $(FLAGS1) -o bin/$(EXE) obj/$(OBJ) obj/main.o

clean:
	rm -f obj/$(OBJ) obj/main.o bin/$(EXE)