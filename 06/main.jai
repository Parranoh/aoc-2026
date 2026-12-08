Pos :: struct {
	x, y: s64;
}

ids :: s64.[1, 2, 3];
anchors :: Pos.[
	.{ 47, 30 },
	.{ 29, 59 },
	.{ 56, 35 },
];

query: s64 : 2026;

main :: () {
	input := read_entire_file("input.txt");
	edge_list := parse_edges(input);
	g := edge_list_to_offset_array(edge_list);
	q, corners: [..] s64;
	array_reserve(*q, g.offsets.count);
	dist: [..] s64;
	array_resize(*dist, g.offsets.count);
	for :vertices g {
		if degree(*g, it) == 2 array_add(*corners, it);
	}
	array_add(*q, ..corners);
	assert(q.count == 4);
	bfs(*g, dist, *q);
	middle := q[q.count-1];
	print("%\n", middle);
	offset := dist[middle];

	origin := pop(*corners);
	array_reset_keeping_memory(*q);
	array_add(*q, origin);
	bfs(*g, dist, *q);
	opposite := q[q.count-1];
	one := array_unordered_remove_by_value(*corners, opposite, stop_after_first = true);
	assert(one == 1);

	coordinates: [..] Pos;
	array_reserve(*coordinates, g.offsets.count);
	for d, v: dist {
		array_add(*coordinates, .{ d+offset, d-offset });
	}
	array_reset_keeping_memory(*q);
	right := pop(*corners);
	array_add(*q, right);
	bfs(*g, dist, *q);
	for d, v: dist {
		coordinates[v].x -= d;
		coordinates[v].y += d;
		coordinates[v].x /= 2;
		coordinates[v].y /= 2;
	}

	dx: s64 : anchors[0].x-anchors[1].x;
	dy: s64 : anchors[0].y-anchors[1].y;
	x0 := coordinates[ids[0]].x;
	y0 := coordinates[ids[0]].y;
	x1 := coordinates[ids[1]].x;
	y1 := coordinates[ids[1]].y;
	flip_x, flip_y: bool;
	swap := abs(x0-x1) != abs(dx);
	if !swap {
		flip_x = x0-x1 != dx;
		flip_y = y0-y1 != dy;
	} else {
		flip_x = y0-y1 != dx;
		flip_y = x0-x1 != dy;
	}
	off_x := anchors[0].x - (ifx !swap then x0 else y0) * (1-2*xx flip_x);
	off_y := anchors[0].y - (ifx !swap then y0 else x0) * (1-2*xx flip_y);
	p := coordinates[query];
	print("%,%\n",
		(ifx !swap then p.x else p.y)*(1-2*xx flip_x)+off_x,
		(ifx !swap then p.y else p.x)*(1-2*xx flip_y)+off_y,
	);
}

parse_edges :: (input: string) -> [..] Edge {
	input := input;
	edges: [..] Edge;
	v, ok := parse_int(*input, s64, delimiters = "-\n");
	assert(ok);
	while ok {
		while input[0] != "\n" {
			assert(input[0] == "-" || input[0] == ",");
			drop_bytes(*input, 1);
			w:, ok = parse_int(*input, s64, delimiters = ",\n");
			assert(ok);
			array_add(*edges, .{ v, w }, .{ w, v });
		}
		v, ok = parse_int(*input, s64, delimiters = "-");
	}
	return edges;
}

#import "Basic";
#import "File";
#import "Math";
#import "String";
#import,file "../lib.jai";
