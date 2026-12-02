main :: () {
	input, ok := read_entire_file("input.txt");
	assert(ok);
	counts: [6]int;
	distance := 0;
	for input {
		curr := distance % 6;
		next: int = ---;
		if it == {
			case "r";
				next = 6;
				counts[0] += 1;
			case "o";
				next = 7;
				counts[1] += 1;
			case "y";
				next = 8;
				counts[2] += 1;
			case "g";
				next = 9;
				counts[3] += 1;
			case "b";
				next = 10;
				counts[4] += 1;
			case "v";
				next = 11;
				counts[5] += 1;
			case;
				continue;
		}
		step := next - curr;
		if step > 6 then step -= 6;
		distance += step;
	}
	print("%\n", distance);
	dist2, loss := 0;
	dist2 += counts[0] * 6;
	for < i: 1..5 {
		loss += 1;
		if counts[i] {
			dist2 += counts[i] * 6 - loss;
			loss = 0;
		}
	}
	print("%\n", dist2);
}

#import "Basic";
#import "File";

// vim:ft=c
