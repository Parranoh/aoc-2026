Map :: struct {
	layout: string;
	width, height: s64;
}

main :: () {
	input := read_entire_file("input.txt");
	maps := paragraphs(input);

	product1 := 1;
	product2 := 1;
	for map: maps {
		using map;

		edge_list: [..] Edge; defer array_free(edge_list);
		q: [..] s64; defer array_free(q);

		for y: 1..height-2 for x: 1..width-2 {
			idx := y*(width+1) + x;
			if layout[idx] == "#" then continue;
			array_add(*edge_list,
				.{ idx, ifx layout[idx-1        ] == "#" then idx else idx-1         },
				.{ idx, ifx layout[idx+1        ] == "#" then idx else idx+1         },
				.{ idx, ifx layout[idx-(width+1)] == "#" then idx else idx-(width+1) },
				.{ idx, ifx layout[idx+(width+1)] == "#" then idx else idx+(width+1) },
			);
			if layout[idx] == "S" then array_add(*q, idx);
		}
		num_robots := q.count;
		square_size := width/num_robots - 1;
		assert(width == num_robots*(square_size+1) + 1);

		g := edge_list_to_offset_array(edge_list); defer graph_free(g);
		dist := NewArray((width+1)*height, s64); defer array_free(dist);

		bfs(*g, dist, *q);

		sum := 0;
		for layout if it == "@" then sum += dist[it_index];
		product1 *= sum;

		if num_robots <= 1 {
			product2 *= sum;
			continue;
		}
		state := NewArray(num_robots, s64); defer array_free(state);
		start := 0;
		target := 0;
		for state {
			target *= square_size*square_size;
			target += square_size*square_size - 1;
		}
		unpack(start, square_size, *state);

		dist2: Table(s64, s64); defer deinit(*dist2);
		table_add(*dist2, start, 0);
		settled: Table(s64, void); defer deinit(*settled);
		pq: Heap(s64, s64); defer array_free(pq.entries);
		heuristic := 0;
		for state heuristic = max(heuristic, dist[it]);
		heap_insert(*pq, start, heuristic);

		while pq.entries {
			v := heap_extract_min(*pq);

			_, dont_skip := find_or_add(*settled, v);
			if !dont_skip then continue;
			found, dv := table_find(*dist2, v);
			assert(found);
			if v == target {
				product2 *= dv;
				break;
			}

			for i: 0..3 {
				unpack(v, square_size, *state);
				for * state {
					it.* = g.neighbors[g.offsets[it.*]+i];
				}
				w := pack(state, square_size);
				dw, newly_reached := find_or_add(*dist2, w);
				if newly_reached || dv+1 < dw.* {
					heuristic := 0;
					for state heuristic = max(heuristic, dist[it]);
					dw.* = dv + 1;
					heap_insert(*pq, w, dw.*+heuristic);
				}
			}
		}
	}
	print("%\n%\n", product1, product2);
}

pack :: (positions: [] s64, square_size: s64) -> s64 {
	width_including_newline := positions.count*(square_size+1) + 2;
	res := 0;
	factor := 1;
	for positions {
		y := it/width_including_newline - 1;
		x := it%width_including_newline - it_index*(square_size+1) - 1;
		pos := y*square_size + x;
		res += pos*factor;
		factor *= square_size*square_size;
	}
	return res;
}

unpack :: (p: s64, square_size: s64, positions: *[] s64) {
	width_including_newline := positions.count*(square_size+1) + 2;
	for * positions.* {
		pos := p % (square_size*square_size);
		p /= square_size*square_size;
		x_in_square := pos%square_size;
		y_in_square := pos/square_size;
		global_x := x_in_square + it_index*(square_size+1) + 1;
		global_y := y_in_square+1;
		it.* = global_y*width_including_newline + global_x;
	}
}

paragraphs :: (input: string) -> [] Map {
	input := input;
	res: [..] Map;
	while input {
		width := find_index_from_left(input, #char "\n");
		map := Map.{
			layout = input,
			width = width,
			height = 1,
		};
		while map.height*(map.width+1) < input.count && input[map.height*(map.width+1)] != "\n" {
			map.height += 1;
		}
		map.layout.count = (map.width+1) * map.height;
		drop_bytes(*input, min(input.count, map.layout.count+1));
		array_add(*res, map);
	}
	return res;
}

#import "Hash_Table";
#import,file "./lib.jai";
