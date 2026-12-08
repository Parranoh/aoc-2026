DEBUG :: false;

Instruction :: struct {
	Kind :: enum {
		ABSOLUTE;
		RELATIVE;
		BETWEEN;
	}
	pos: Pos;
	this, other1, other2: s64;
	kind: Kind;
}

query1 :: "SHOVEL";
query2 :: "X";

main :: () {
	input := read_entire_file("input.txt");
	given_instructions, labels, label_to_id := parse_instructions(input);
	extra_instructions := generate_extra_instructions(given_instructions, labels);
	instructions: [..] Instruction;
	array_reserve(*instructions, given_instructions.count+extra_instructions.count);
	array_add(*instructions, ..given_instructions);
	array_add(*instructions, ..extra_instructions);
	edge_list: [..] Edge;
	missing_pieces: [..] s8;
	array_resize(*missing_pieces, instructions.count);
	q: [..] *Instruction;
	for *instructions {
		array_add(*edge_list, .{ it.this, it_index });
		if #complete it.kind == {
			case .ABSOLUTE;
				array_add(*q, it);
			case .RELATIVE;
				missing_pieces[it_index] = 1;
				array_add(*edge_list, .{ it.other1, it_index });
			case .BETWEEN;
				missing_pieces[it_index] = 2;
				array_add(*edge_list, .{ it.other1, it_index }, .{ it.other2, it_index });
		}
	}
	dag := edge_list_to_offset_array(edge_list);
	positions: [..] Pos;
	settled: [..] bool;
	array_resize(*positions, labels.count);
	array_resize(*settled, labels.count);
	while q {
		instr := pop(*q);
		using instr;
		if #complete kind == {
			case .ABSOLUTE;
				assert(!settled[this]);
				positions[this] = pos;
				settled[this] = true;
				for neighbors(dag, this) {
					missing_pieces[it] -= 1;
					if missing_pieces[it] == 0 then array_add(*q, *instructions[it]);
				}
			case .RELATIVE;
				if !settled[this] {
					assert(settled[other1]);
					positions[this].x = positions[other1].x + pos.x;
					positions[this].y = positions[other1].y + pos.y;
					settled[this] = true;
					for neighbors(dag, this) {
						missing_pieces[it] -= 1;
						if missing_pieces[it] == 0 then array_add(*q, *instructions[it]);
					}
				} else if !settled[other1] {
					positions[other1].x = positions[this].x - pos.x;
					positions[other1].y = positions[this].y - pos.y;
					settled[other1] = true;
					for neighbors(dag, other1) {
						missing_pieces[it] -= 1;
						if missing_pieces[it] == 0 then array_add(*q, *instructions[it]);
					}
				} else {
					assert(false);
				}
			case .BETWEEN;
				if !settled[this] {
					assert(settled[other1] && settled[other2]);
					positions[this].x = (positions[other1].x + positions[other2].x)/2;
					positions[this].y = (positions[other1].y + positions[other2].y)/2;
					settled[this] = true;
					for neighbors(dag, this) {
						missing_pieces[it] -= 1;
						if missing_pieces[it] == 0 then array_add(*q, *instructions[it]);
					}
				} else if !settled[other1] {
					assert(settled[this] && settled[other2]);
					positions[other1].x = 2*positions[this].x - positions[other2].x;
					positions[other1].y = 2*positions[this].y - positions[other2].y;
					settled[other1] = true;
					for neighbors(dag, other1) {
						missing_pieces[it] -= 1;
						if missing_pieces[it] == 0 then array_add(*q, *instructions[it]);
					}
				} else if !settled[other2] {
					assert(settled[this] && settled[other1]);
					positions[other2].x = 2*positions[this].x - positions[other1].x;
					positions[other2].y = 2*positions[this].y - positions[other1].y;
					settled[other2] = true;
					for neighbors(dag, other2) {
						missing_pieces[it] -= 1;
						if missing_pieces[it] == 0 then array_add(*q, *instructions[it]);
					}
				} else {
					assert(false);
				}
		}
	}
	ok, query_id := table_find(*label_to_id, query1);
	assert(ok);
	assert(settled[query_id]);
	print("%,%\n", positions[query_id].x, positions[query_id].y);
	ok, query_id = table_find(*label_to_id, query2);
	assert(ok);
	assert(settled[query_id]);
	print("%,%\n", positions[query_id].x, positions[query_id].y);
}

generate_extra_instructions :: (instructions: [] Instruction, labels: [] string) -> [] Instruction {
	res: [..] Instruction;
	edge_list: [..] Edge;
	for instructions {
		using it;
		if kind == .BETWEEN {
			array_add(*edge_list, .{ this, it_index });
		}
	}
	by_this := edge_list_to_offset_array(edge_list);
	for :vertices id: by_this {
		for index1: neighbors(by_this, id) {
			for index2: neighbors(by_this, id) {
				if index1 >= index2 continue;
				instr1 := instructions[index1];
				instr2 := instructions[index2];
				assert(instr1.kind == .BETWEEN && instr2.kind == .BETWEEN);
				assert(instr1.this == instr2.this);
				if instr1.other1 == instr2.other1 {
					array_add(*res, .{ kind = .RELATIVE, this = instr1.other2, other1 = instr2.other2 });
				} else if instr1.other1 == instr2.other2 {
					array_add(*res, .{ kind = .RELATIVE, this = instr1.other2, other1 = instr2.other1 });
				} else if instr1.other2 == instr2.other1 {
					array_add(*res, .{ kind = .RELATIVE, this = instr1.other1, other1 = instr2.other2 });
				} else if instr1.other2 == instr2.other2 {
					array_add(*res, .{ kind = .RELATIVE, this = instr1.other1, other1 = instr2.other1 });
				}
			}
		}
	}
	array_reset_keeping_memory(*edge_list);
	for instructions {
		using it;
		if kind == .BETWEEN {
			array_add(*edge_list, .{ other1, it_index });
		}
	}
	by_other1 := edge_list_to_offset_array(edge_list);
	for :vertices id: by_other1 {
		for index1: neighbors(by_other1, id) {
			for index2: neighbors(by_other1, id) {
				if index1 >= index2 continue;
				instr1 := instructions[index1];
				instr2 := instructions[index2];
				assert(instr1.kind == .BETWEEN && instr2.kind == .BETWEEN);
				assert(instr1.other1 == instr2.other1);
				if instr1.other2 == instr2.other2 {
					array_add(*res, .{ kind = .RELATIVE, this = instr1.this, other1 = instr2.this });
				}
			}
		}
	}
	for instr1, idx1: instructions {
		if instr1.kind != .RELATIVE then continue;
		for instr2, idx2: instructions {
			if idx1 >= idx2 then continue;
			if instr2.kind != .RELATIVE then continue;
			a, b, c, d := 0;

			#if false for 0..0 {
				if instr1.pos == instr2.pos {
					a, b = minmax(instr1.this, instr2.other1);
					c, d = minmax(instr2.this, instr1.other1);
				} else if instr1.pos.x == -instr2.pos.x && instr1.pos.y == -instr2.pos.y {
					a, b = minmax(instr1.this, instr2.this);
					c, d = minmax(instr1.other1, instr2.other1);
				} else {
					break;
				}
				for idx_ab: neighbors(by_other1, a) {
					instr_ab := instructions[idx_ab];
					assert(instr_ab.kind == .BETWEEN && instr_ab.other1 == a);
					if instr_ab.other2 != b then continue;
					for idx_cd: neighbors(by_other1, c) {
						instr_cd := instructions[idx_cd];
						assert(instr_cd.kind == .BETWEEN && instr_cd.other1 == c);
						if instr_cd.other2 != d then continue;
						array_add(*res, .{ kind = .RELATIVE, this = instr_ab.this, other1 = instr_cd.this });
					}
				}
			}

			for 0..0 {
				if instr1.pos == instr2.pos {
					a, b = minmax(instr1.this,   instr2.this);
					c, d = minmax(instr1.other1, instr2.other1);
				} else if instr1.pos.x == -instr2.pos.x && instr1.pos.y == -instr2.pos.y {
					a, b = minmax(instr1.this,   instr2.other1);
					c, d = minmax(instr1.other1, instr2.this);
				} else {
					break;
				}
				for idx_ab: neighbors(by_other1, a) {
					instr_ab := instructions[idx_ab];
					assert(instr_ab.kind == .BETWEEN && instr_ab.other1 == a);
					if instr_ab.other2 != b then continue;
					for idx_cd: neighbors(by_other1, c) {
						instr_cd := instructions[idx_cd];
						assert(instr_cd.kind == .BETWEEN && instr_cd.other1 == c);
						if instr_cd.other2 != d then continue;
						array_add(*res, .{
							kind = .RELATIVE,
							this = instr_ab.this,
							other1 = instr_cd.this,
							pos = instr1.pos,
						});
					}
				}
			}
		}
	}
	return res;
}

parse_instructions ::
	(input: string)
	->
	[] Instruction,
	labels: [] string,
	label_to_id: Table(string, s64)
{
	labels: [..] string;
	label_to_id: Table(string, s64);
	ptr := input;
	num_instructions := 0;
	word, ok := parse_token(*ptr);
	while ok {
		if "A" <= word[0] && word[0] <= "Z" {
			entry, new := find_or_add(*label_to_id, word);
			if new {
				entry.* = labels.count;
				array_add(*labels, word);
			}
		} else if word[0] == "i" {
			num_instructions += 1;
		}
		word, ok = parse_token(*ptr);
	}
	ptr = input;
	instructions: [..] Instruction;
	array_reserve(*instructions, num_instructions);
	for 0..num_instructions-1 {
		instr: Instruction;
		label, ok := parse_token(*ptr);
		assert(ok);
		found:, instr.this = table_find(*label_to_id, label);
		assert(found);
		drop_bytes(*ptr, 4); // " is "
		if ptr[0] == {
			case "a";
				instr.kind = .ABSOLUTE;
				drop_bytes(*ptr, 3); // "at "
				instr.pos.x=, ok := parse_int(*ptr, delimiters = ",");
				assert(ok);
				drop_bytes(*ptr, 1); // ","
				instr.pos.y, ok = parse_int(*ptr, spaces = "\n");
				assert(ok);
				drop_bytes(*ptr, 1); // "\n"
			case "b";
				instr.kind = .BETWEEN;
				drop_bytes(*ptr, 8); // "between "
				other, ok := parse_token(*ptr);
				assert(ok);
				found:, instr.other1 = table_find(*label_to_id, other);
				assert(found);
				drop_bytes(*ptr, 5); // " and "
				other, ok = parse_token(*ptr);
				assert(ok);
				found, instr.other2 = table_find(*label_to_id, other);
				assert(found);
				if instr.other1 > instr.other2 then swap(*instr.other1, *instr.other2);
			case;
				instr.kind = .RELATIVE;
				instr.pos.x=, ok := parse_int(*ptr, delimiters = ",");
				assert(ok);
				drop_bytes(*ptr, 1); // ","
				instr.pos.y, ok = parse_int(*ptr);
				assert(ok);
				drop_bytes(*ptr, 6); // " from "
				other:, ok = parse_token(*ptr);
				found:, instr.other1 = table_find(*label_to_id, other);
				if instr.this > instr.other1 {
					swap(*instr.this, *instr.other1);
					instr.pos.x = -instr.pos.x;
					instr.pos.y = -instr.pos.y;
				}
				assert(found);
		}
		array_add(*instructions, instr);
	}
	return instructions, labels, label_to_id;
}

#import "Basic";
#import "File";
#import "String";
#import "Hash_Table";
#import,file "../lib.jai";
