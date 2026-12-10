main :: () {
	input := read_entire_file("input.txt");
	defer free(input);
	res: u64;
	one_barcode : String_Builder;
	while input {
		found, line, input= := split_from_left(input, "\n");
		assert(found);
		append(*one_barcode, line);
		res += compute_num_instructions(line);
	}
	print("%\n", res);
	barcode := builder_to_string(*one_barcode);
	defer free(barcode);
	print("%\n", compute_num_instructions(barcode));
}

compute_num_instructions :: (s: string) -> u64 {
	for 1..cast(u64)s.count-1 {
		if can_print_with_instructions(s, it) then return it;
	}
	return xx s.count;
}

can_print_with_instructions :: (s: string, period: u64) -> bool {
	instructions: [..] u8;
	defer array_free(instructions);
	array_reserve(*instructions, xx period);
	for 0..period-1 array_add(*instructions, "?");
	for s {
		if it != "?" {
			instr := *instructions[xx it_index % period];
			if instr.* == "?" then instr.* = it;
			else if instr.* != it then return false;
		}
	}
	return true;
}

#import "Basic";
#import "File";
#import "String";
