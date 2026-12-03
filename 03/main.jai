Pos :: struct {
	x, y: int;
}

main :: () {
	input := read_entire_file("input.txt");
	map_size := find_index_from_left(input, "\n");
	assert(map_size > 0);
	assert(input.count == map_size * (map_size + 1));
	num_squares := 0;
	trees: [..] Pos;
	for x: 0..map_size-1 {
		for y: 0..map_size-1 {
			if input[x + y * (map_size+1)] == "#" then array_add(*trees, .{ x, y });
		}
	}
	for x: 0..map_size-2 {
		for y: 0..map_size-2 {
			if input[x + y * (map_size + 1)] == "#" {
				for s: 1..map_size-1-max(x, y) {
					if input[x + s + y * (map_size + 1)] == "#"
						&& input[x + (y + s) * (map_size + 1)] == "#"
						&& input[x + s + (y + s) * (map_size + 1)] == "#"
						then num_squares += 1;
				}
			}
		}
	}
	print("%\n", num_squares);

	for trees {
		for j: it_index+1..trees.count-1 {
			jt := trees[j];
			dx := jt.x - it.x;
			dy := jt.y - it.y;
			if dx <= 0 || dy <= 0 then continue;
			t3 := Pos.{ it.x-dy, it.y+dx };
			t4 := Pos.{ jt.x-dy, jt.y+dx };
			if t3.x < 0 || t3.y >= map_size
				|| t4.x < 0 || t4.y >= map_size
				then continue;
			t3_index := t3.x + t3.y*(map_size+1);
			t4_index := t4.x + t4.y*(map_size+1);
			if input[t3_index] == "#"
				&& input[t4_index] == "#"
				then num_squares += 1;
		}
	}
	print("%\n", num_squares);
}

#import "Basic";
#import "File";
#import "String";
// vim:ft=c
