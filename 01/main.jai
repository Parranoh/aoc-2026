main :: () {
	str, ok := read_entire_file("input.txt");
	assert(ok);
	ht: [..] int;
	defer array_free(ht);
	id:, ok = parse_int(*str, spaces = "\n");
	while ok {
		while ht.count <= id array_add(*ht, 0);
		ht[id] += 1;
		id, ok = parse_int(*str, spaces = "\n");
	}
	max_val, max_elem := 0;
	for ht {
		if it > max_val {
			max_val = it;
			max_elem = it_index;
		}
	}
	ht[max_elem] = 0;
	first := max_elem;
	max_val = 0;
	for ht {
		if it > max_val {
			max_val = it;
			max_elem = it_index;
		}
	}
	ht[max_elem] = 0;
	second := max_elem;
	max_val = 0;
	for ht {
		if it > max_val {
			max_val = it;
			max_elem = it_index;
		}
	}
	print("%\n", first * second * max_elem);

	min_val, min_elem := ht.count;
	for ht {
		if it > 0 && it < min_val {
			min_val = it;
			min_elem = it_index;
		}
	}
	ht[min_elem] = 0;
	least := min_elem;
	min_val = ht.count;
	for ht {
		if it > 0 && it < min_val {
			min_val = it;
			min_elem = it_index;
		}
	}
	ht[min_elem] = 0;
	least2 := min_elem;
	min_val = ht.count;
	for ht {
		if it > 0 && it < min_val {
			min_val = it;
			min_elem = it_index;
		}
	}
	print("%\n", least * least2 * min_elem);
}

#import "Basic";
#import "File";
#import "String";

// vim:ft=c
