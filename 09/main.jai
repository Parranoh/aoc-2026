NEIGHBORS :: Pos.[
	.{  0, -1 },
	.{ +1,  0 },
	.{  0, +1 },
	.{ -1,  0 },
];

TRACES :: u8.[
	0b0011, // L
	0b0101, // |
	0b0110, // F
	0b1001, // J
	0b1010, // -
	0b1100, // 7
];
UNKNOWN: u8 : 0b10000;

width, height: s64;
out_of_bounds :: (using pos: Pos) -> bool #expand {
	return 0 > x || x >= width || 0 > y || y >= height;
}

main :: () {
	input := read_entire_file("input.txt");
	width = find_index_from_left(input, #char "\n");
	height = input.count / (width+1);
	assert(input.count == (width+1) * height);
	board := resizable(make_board(input));

	ok := forced_completions(board);
	assert(ok);
	print("%\n", time(board));

	ok = all_completions(board);
	assert(ok);
	assert(is_complete(board));
	print("%\n", time(board));
}

all_completions :: (board: [] u8) -> consistent: bool {
	uf := make_union_find(board.count);
	for y: 0..height-1 for x: 0..width-1 {
		c := board[y*width + x];
		if !known(c) then continue;
		for NEIGHBORS {
			if (c & (1<<it_index)) != 0 {
				uf_union(*uf, y*width+x, (y+it.y)*width+x+it.x);
			}
		}
	}
	change := true;
	while change {
		change = false;
		for y: 0..height-1 for x: 0..width-1 {
			pos := Pos.{ x, y };
			if known(board[y*width + x]) then continue;
			must, cannot: u8;
			neighbors := .[
				pos+NEIGHBORS[0],
				pos+NEIGHBORS[1],
				pos+NEIGHBORS[2],
				pos+NEIGHBORS[3],
			];
			for neighbors {
				dir: u8 = cast(u8)(1 << it_index);
				if out_of_bounds(it) {
					cannot |= dir;
					continue;
				}
				c := board[it.y*width + it.x];
				if known(c) then (ifx c & flip(dir) then *must else *cannot).* |= dir;
			}
			if popcount(must) > 2 || popcount(cannot) > 2 {
				return false;
			}
			connect :: (trace: u8) #expand {
				board[y*width + x] = trace;
				n1 := neighbors[bit_scan_forward(trace)-1];
				n2 := neighbors[bit_scan_reverse(trace)-1];
				uf_union(*uf, y*width+x, n1.y*width+n1.x);
				uf_union(*uf, y*width+x, n2.y*width+n2.x);
				change = true;
			}
			if popcount(must) == 2 {
				connect(must);
			} else if popcount(cannot) == 2 {
				connect(cannot ^ 0b1111);
			} else {
				choice: u8;
				num_choices := 0;
				for t: TRACES {
					if (must & ~t) || (cannot & t) then continue;
					n1 := neighbors[bit_scan_forward(t)-1];
					n2 := neighbors[bit_scan_reverse(t)-1];
					s1 := uf_find(*uf, n1.y*width + n1.x);
					s2 := uf_find(*uf, n2.y*width + n2.x);
					if (s1 == s2) then continue;
					choice = t;
					num_choices += 1;
				}
				if num_choices == 1 then connect(choice);
			}
		}
	}
	return true;
}

forced_completions :: (board: [] u8) -> consistent: bool {
	q: [..] Pos;
	defer array_free(q);
	array_reserve_liberally(*q, width*height);
	for y: 0..height-1 for x: 0..width-1 {
		array_add(*q, .{ x, y });
	}
	while q {
		pos := pop(*q);
		if out_of_bounds(pos) then continue;
		using pos;
		if known(board[y*width + x]) then continue;
		must, cannot: u8;
		neighbors := .[
			pos+NEIGHBORS[0],
			pos+NEIGHBORS[1],
			pos+NEIGHBORS[2],
			pos+NEIGHBORS[3],
		];
		for neighbors {
			dir: u8 = cast(u8)(1 << it_index);
			if out_of_bounds(it) {
				cannot |= dir;
				continue;
			}
			c := board[it.y*width + it.x];
			if known(c) then (ifx c & flip(dir) then *must else *cannot).* |= dir;
		}
		if popcount(must) > 2 || popcount(cannot) > 2 {
			return false;
		}
		if popcount(must) == 2 {
			board[y*width + x] = must;
		} else if popcount(cannot) == 2 {
			board[y*width + x] = cannot ^ 0b1111;
		} else {
			// try again later
			#if false print("could not find anything for %, must=%, cannot=%\n",
				pos,
				formatInt(must,   base=2, minimum_digits=4),
				formatInt(cannot, base=2, minimum_digits=4),
			);
			continue;
		}
		#if false print("set % to %, must=%, cannot=%\n",
			pos,
			formatInt(board[y*width + x], base=2, minimum_digits=4),
			formatInt(must,               base=2, minimum_digits=4),
			formatInt(cannot,             base=2, minimum_digits=4),
		);
		array_add(*q, ..neighbors);
	}
	return true;
}

time :: (board: [] u8) -> s64 {
	res := 0;
	for y: 0..height-1 for x: 0..width-1 {
		factor := 1 + y + 1000*x;
		base := 0;
		if board[y*width + x] == {
			case 0b0101; base = 2;
			case 0b1010; base = 3;
			case 0b0110; base = 5;
			case 0b1100; base = 7;
			case 0b0011; base = 11;
			case 0b1001; base = 13;
		}
		res += base*factor;
	}
	return res;
}

make_board :: (input: string) -> [] u8 {
	board := NewArray(width * height, u8, initialized = false);
	for y: 0..height-1 for x: 0..width-1 {
		if input[y*(width+1) + x] == {
			case "F"; board[y*width + x] = 0b0110;
			case "J"; board[y*width + x] = 0b1001;
			case "7"; board[y*width + x] = 0b1100;
			case "L"; board[y*width + x] = 0b0011;
			case "-"; board[y*width + x] = 0b1010;
			case "|"; board[y*width + x] = 0b0101;
			case "#"; board[y*width + x] = 0b0000;
			case "."; board[y*width + x] = UNKNOWN;
			case;     assert(false);
		}
	}
	return board;
}

known :: inline (c: u8) -> bool {
	return (c & UNKNOWN) == 0;
}

flip :: inline (c: u8) -> u8 {
	assert(known(c));
	return ((c | (c << 4)) >> 2) & 0b1111;
}

is_complete :: (board: [] u8) -> bool {
	for board if !known(it) then return false;
	return true;
}

#import "Bit_Operations";
#import,file "../lib.jai";
