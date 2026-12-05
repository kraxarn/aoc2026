package day05

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

CommandType :: enum {
	Append,
	Multiply,
	Divide,
	Replace,
	Octal,
	Backspace,
}

Command :: struct {
	type: CommandType,
	a:    int,
	b:    int,
}

command_parse :: proc(value: string) -> Command {
	if value == "[oct]" {
		return Command{type = .Octal}
	}

	if value == "[bksp]" {
		return Command{type = .Backspace}
	}

	if strings.has_prefix(value, "[*") {
		sub, ok := strings.substring(value, 2, len(value) - 1)
		fmt.assertf(ok, "Substring error")

		a: int
		a, ok = strconv.parse_int(sub)
		fmt.assertf(ok, "Invalid int: %v", sub)

		return Command{type = .Multiply, a = a}
	}

	if strings.has_prefix(value, "[/") {
		sub, ok := strings.substring(value, 2, len(value) - 1)
		fmt.assertf(ok, "Substring error")

		a: int
		a, ok = strconv.parse_int(sub)
		fmt.assertf(ok, "Invalid int: %v", sub)

		return Command{type = .Divide, a = a}
	}

	if strings.contains(value, "->") {
		sub, ok := strings.substring(value, 1, len(value) - 1)
		fmt.assertf(ok, "Substring error")

		parts := strings.split(sub, "->")
		fmt.assertf(len(parts) == 2, "Invalid parts: %v", parts)

		a: int
		a, ok = strconv.parse_int(parts[0])
		fmt.assertf(ok, "Invalid int: %v", sub)

		b: int
		b, ok = strconv.parse_int(parts[1])
		fmt.assertf(ok, "Invalid int: %v", sub)

		return Command{type = .Replace, a = a, b = b}
	}

	sub, ok := strings.substring(value, 1, len(value) - 1)
	fmt.assertf(ok, "Substring error")

	a: int
	a, ok = strconv.parse_int(sub)
	fmt.assertf(ok, "Invalid int: %v", sub)

	return Command{type = .Append, a = a}
}

parse_int :: proc(str: string) -> int {
	result, ok := strconv.parse_int(str)
	fmt.assertf(ok, "Invalid int: %v", str)
	return result
}

substring :: proc(str: string, start, end: int) -> string {
	sub, ok := strings.substring(str, start, end)
	fmt.assertf(ok, "Invalid substring")
	return sub
}

exec :: proc(cmds: []Command) -> int {
	result := 0
	for cmd in cmds {
		switch cmd.type {
		case .Append:
			if result == 0 {
				result = cmd.a
			} else {
				str := fmt.aprint(result, cmd.a, sep = "")
				result = parse_int(str)
			}
		case .Multiply:
			result *= cmd.a
		case .Divide:
			result /= cmd.a
		case .Replace:
			str := fmt.aprint(result)
			str, _ = strings.replace_all(str, fmt.aprint(cmd.a), fmt.aprint(cmd.b))
			result = parse_int(str)
		case .Octal:
			str := fmt.aprintf("%o", result)
			result = parse_int(str)
		case .Backspace:
			str := fmt.aprint(result)
			result = len(str) > 1 ? parse_int(substring(str, 0, len(str) - 1)) : 0
		}
	}
	return result
}

main :: proc() {
	data, err := os.read_entire_file_from_path("input/05", context.allocator)
	fmt.assertf(err == nil, "I/O error: %v", err)
	defer delete(data, context.allocator)

	cmd_strs: []string
	cmd_strs, err = strings.split(string(data), " ")

	commands: [dynamic]Command
	for str in cmd_strs {
		append(&commands, command_parse(str))
	}

	numbers := make(map[int]struct{})
	defer delete(numbers)

	numbers[exec({})] = {}
	for cmd1 in commands {
		numbers[exec({cmd1})] = {}
		for cmd2 in commands {
			numbers[exec({cmd1, cmd2})] = {}
			for cmd3 in commands {
				numbers[exec({cmd1, cmd2, cmd3})] = {}
			}
		}
	}

	result := 0
	for num in numbers {
		result += num
	}
	fmt.println("part 1:", result)
}
