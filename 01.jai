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
	{
		first := find_max(ht);
		ht[first] = 0;
		second := find_max(ht);
		ht[second] = 0;
		third := find_max(ht);
		print("%\n", first * second * third);
	}
	{
		first := find_min(ht);
		ht[first] = 0;
		second := find_min(ht);
		ht[second] = 0;
		third := find_min(ht);
		print("%\n", first * second * third);
	}
}

find_max :: (a: [] int) -> int {
	res := -1;
	max := -1;
	for a {
		if it > max {
			max = it;
			res = it_index;
		}
	}
	return res;
}

find_min :: (a: [] int) -> int {
	res := -1;
	min := -1;
	for a {
		if it > 0 && (min < 0 || it < min) {
			min = it;
			res = it_index;
		}
	}
	return res;
}

#import "Basic";
#import "File";
#import "String";
