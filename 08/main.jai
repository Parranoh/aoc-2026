large :: 100_000_000_000_000;
sqrt_large :: 14_142_135;
required_length :: 2*sqrt_large + 1;
sqrt_sqrt_large :: 7521;

main :: () {
	input := read_entire_file("input.txt");
	drop_bytes(*input, 6); // "Seed: "
	seed, ok := parse_token(*input, delimiters = "", spaces = "\n");
	assert(ok);
	drop_bytes(*input, 17); // "\nPassword start: "
	password_start:, ok = parse_int(*input, spaces = "\n");
	assert(ok);
	password_start -= 1;
	drop_bytes(*input, 18); // "\nPassword length: "
	password_length:, ok = parse_int(*input, spaces = "\n");
	assert(ok);

	str: [..] u8;
	array_reserve(*str, required_length);
	for seed array_add(*str, it);

	for i: 0..sqrt_sqrt_large-1 {
		assert(str.count == seed.count+i*(i+1)/2);
		for < j: 0..i array_add(*str, str[i + j]);
	}
	assert(password_start+password_length < str.count);
	password1 := slice(to_string(str), password_start, password_length);
	print("%\n", password1);
	buf: [..] u8;
	array_reserve(*buf, password_length);
	offset := large+password_start - seed.count-sqrt_large*(sqrt_large+1)/2;
	for 0..password_length-1 {
		array_add(*buf, str[required_length-1-offset-it]);
	}
	password2 := to_string(buf);
	print("%\n", password2);
}

#import "Basic";
#import "File";
#import "String";
#import,file "../lib.jai";
