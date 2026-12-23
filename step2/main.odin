package main

import "core:fmt"

increment :: proc(value: int) -> int {
	return value + 1
}

main :: proc() {
	counter := 7
	
	fmt.println(counter)
	counter = increment(counter)
	fmt.println(counter)
}
