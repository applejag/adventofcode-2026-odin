package main

import "core:flags"
import "core:log"
import "core:os"
import "core:sort"
import "core:strconv"
import "core:strings"
import "core:testing"

main :: proc() {
	context.logger = log.create_console_logger(
		opt = {.Level, .Short_File_Path, .Line, .Terminal_Color},
	)

	Options :: struct {
		input: ^os.File `args:"pos=0,file=r" usage:"Advent of code puzzle input"`,
	}
	opt: Options

	flags.parse_or_exit(&opt, os.args, .Unix, .Auto)

	log.debug("reading input file")
	input_data: []byte
	if opt.input != nil {
		data, err := os.read_entire_file(opt.input, context.allocator)
		if err != nil {
			log.errorf("read input file: %s", err)
			os.exit(1)
		}
		input_data = data
	} else {
		data, err := os.read_entire_file("days/day01/input.txt", context.allocator)
		if err != nil {
			log.errorf("read input file: %s", err)
			os.exit(1)
		}
		input_data = data
	}
	defer delete(input_data)

	input := parse(input_data)
	defer delete(input)
	log.debugf("parsed input file, len=%d", len(input))

	result_part1 := part1(input[:])
	log.infof("part 1: %d", result_part1)

	result_part2 := part2(input[:])
	log.infof("part 2: %d", result_part2)
}

part1 :: proc(input: []int) -> int {
	counted := count_elems(input)
	defer delete(counted)

	sort.quick_sort_proc(counted, proc(a, b: Elem) -> int {
		return sort.compare_ints(b.Count, a.Count)
	})

	log.debugf("top #1: %d, appeared %d times", counted[0].N, counted[0].Count)
	log.debugf("top #2: %d, appeared %d times", counted[1].N, counted[1].Count)
	log.debugf("top #3: %d, appeared %d times", counted[2].N, counted[2].Count)
	return counted[0].N * counted[1].N * counted[2].N
}

part2 :: proc(input: []int) -> int {
	counted := count_elems(input)
	defer delete(counted)

	sort.quick_sort_proc(counted, proc(a, b: Elem) -> int {
		return sort.compare_ints(a.Count, b.Count)
	})

	log.debugf("bottom #1: %d, appeared %d times", counted[0].N, counted[0].Count)
	log.debugf("bottom #2: %d, appeared %d times", counted[1].N, counted[1].Count)
	log.debugf("bottom #3: %d, appeared %d times", counted[2].N, counted[2].Count)
	return counted[0].N * counted[1].N * counted[2].N
}

Elem :: struct {
	N:     int,
	Count: int,
}

count_elems :: proc(input: []int) -> []Elem {
	m := make(map[int]int)
	defer delete(m)
	highest := 0

	for n in input {
		m[n] += 1
		if m[n] > highest {
			highest = m[n]
		}
	}

	counted := make([dynamic]Elem, 0, len(m))
	for n, count in m {
		append(&counted, Elem{N = n, Count = count})
	}

	return counted[:]
}

parse :: proc(input: []byte) -> [dynamic]int {
	result := make_dynamic_array([dynamic]int)

	data_str := string(input)
	for line in strings.split_lines_iterator(&data_str) {
		n, _ := strconv.parse_int(line)
		append(&result, n)
	}

	return result
}

@(test)
test_part1 :: proc(t: ^testing.T) {
	input := []int {
		57,
		57,
		55,
		57,
		76,
		78,
		57,
		45,
		43,
		78,
		43,
		76,
		43,
		78,
		57,
		45,
		57,
		76,
		43,
		43,
		76,
	}

	got := part1(input)
	testing.expectf(t, got == 186276, "got=%d", got)
}

@(test)
test_parse :: proc(t: ^testing.T) {
	input_str := """
		57
		57
		55
		57
		76
		78
		57
		45
		43
		78
		43
		76
		43
		78
		57
		45
		57
		76
		43
		43
		76

		"""


	input_bytes := transmute([]byte)input_str
	result := parse(input_bytes)
	defer delete(result)

	testing.expect(t, len(result) > 0)
	testing.expect(t, len(result) == 21)
	testing.expect(t, result[0] == 57)
	testing.expect(t, result[20] == 76)
}
