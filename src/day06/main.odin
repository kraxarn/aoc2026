package day06

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

// len doesn't work, no idea why, maybe a bug in odin?
key_count :: proc(items: map[int]struct{}) -> int {
	i := 0
	for _ in items {
		i += 1
	}
	return i
}

trim :: proc(lights: ^map[int]map[int]struct{}) {
	queue: [dynamic]int

	for id, conns in lights {
		if key_count(conns) < 4 {
			append(&queue, id)
		}
		for conn in conns {
			if !(conn in lights) {
				append(&queue, id)
				break
			}
		}
	}

	for id in queue {
		delete_key(lights, id)
	}
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/06", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	lights := make(map[int]map[int]struct{})
	defer delete(lights)

	str := string(data)
	for line in strings.split_lines_iterator(&str) {
		id_str, ok := strings.substring(line, 0, strings.index_rune(line, '-'))
		fmt.assertf(ok, "Invalid line: '%v'", line)

		id: int
		id, ok = strconv.parse_int(id_str)
		fmt.assertf(ok, "Invalid line: '%v'", line)

		conn_sub: string
		conn_sub, ok = strings.substring_from(line, strings.index_rune(line, '-') + 1)
		fmt.assertf(ok, "Invalid line: '%v'", line)

		conn_strs, err := strings.split(conn_sub, ",")
		fmt.assertf(err == nil, "Split error: %v", err)

		conn := make(map[int]struct{})

		for s in conn_strs {
			conn_id: int
			conn_id, ok = strconv.parse_int(s)
			fmt.assertf(ok, "Invalid line: '%v'", line)
			conn[conn_id] = {}
		}

		lights[id] = conn
	}

	for id, conns in lights {
		for conn in conns {
			if conn in lights {
				m := lights[conn]
				m[id] = {}
			} else {
				m := make(map[int]struct{})
				m[id] = {}
				lights[conn] = m
			}
		}
	}

	for len(lights) > 1 {
		trim(&lights)
	}

	for id in lights {
		fmt.println("part 1:", id)
	}
}
