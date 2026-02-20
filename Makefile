.PHONY : all

all :
	dune build

.PHONY : clean
clean :
	rm -rf _build

.PHONY : test
test :
	make -C test
