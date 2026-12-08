LARGE :: 100_000_000_000_000;

main :: () {
	input := read_entire_file("input.txt");
	drop_bytes(*input, 6); // "Seed: "
	seed, ok := parse_token(*input, delimiters = "", spaces = "\n");
	assert(ok);
	drop_bytes(*input, 17); // "\nPassword start: "
	password_start:, ok = parse_int(*input, spaces = "\n");
	assert(ok);
	drop_bytes(*input, 18); // "\nPassword length: "
	password_length:, ok = parse_int(*input, spaces = "\n");
	assert(ok);

	password_start -= 1;
	password: [..] u8;
	for base: s64.[0, LARGE] {
		for base+password_start..base+password_start+password_length-1 {
			idx := it;
			while idx >= seed.count {
				idx -= seed.count;
				prev: = cast(s64)((sqrt(8*cast(float64)idx+1)-1)/2);
				offset := idx - prev*(prev+1)/2;
				idx = 2*prev - offset;
			}
			array_add(*password, seed[idx]);
		}
		print("%\n", to_string(password));
		array_reset_keeping_memory(*password);
	}
}

#import "Basic";
#import "File";
#import "Math";
#import "String";
#import,file "../lib.jai";
