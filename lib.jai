minmax :: (a: s64, b: s64) -> min: s64, max: s64 {
	if a <= b then return a, b;
	else return b, a;
}

array_reserve_liberally :: inline (a: *[..] $T, desired_capacity: s64) {
	capacity := max(a.allocated, 8);
	while capacity<desired_capacity capacity *= 2;
	array_reserve(a, capacity);
}

array_resize :: inline (a: *[..] $T, desired_count: s64, default_element: $T) {
	if desired_count < a.count {
		array_resize(a, desired_count);
	} else {
		array_reserve_liberally(a, desired_count);
		while a.count < desired_count array_add(default_element);
	}
}

array_grow_to_contain_index :: inline (a: *[..] $T, index: s64) {
	if index < a.count then return;
	array_reserve_liberally(a, index+1);
	array_resize(a, index+1);
}

array_set_all :: inline (a: *[] $T, x: $T) {
	for *a.* it.* = x;
}

drop_bytes :: inline (s: *string, count: s64) {
	assert(count >= 0);
	assert(count <= s.count);
	s.data += count;
	s.count -= count;
}

Pos :: struct {
	x, y: s64;
}

operator == :: inline (a: Pos, b: Pos) -> bool {
	return a.x == b.x && a.y == b.y;
}

operator + :: inline (a: Pos, b: Pos) -> Pos #symmetric {
	return .{ a.x+b.x, a.y+b.y };
}

UnionFind :: struct {
	repr: [] s64;
	size: [] s64;
}

make_union_find :: (n: s64) -> UnionFind {
	repr := NewArray(n, s64, initialized=false);
	for *repr it.* = it_index;
	size := NewArray(n, s64, initialized=false);
	for *size it.* = 1;
	return .{ repr, size };
}

uf_find :: (using uf: *UnionFind, x: s64) -> s64 {
	assert(x < repr.count);
	y := repr[x];
	if y == x then return x;
	res := uf_find(uf, y);
	repr[x] = res; // path compression
	return res;
}

uf_union :: (using uf: *UnionFind, x: s64, y: s64) {
	rx := uf_find(uf, x);
	ry := uf_find(uf, y);
	if rx == ry then return;
	if size[rx] < size[ry] then swap(*rx, *ry);
	repr[ry] = rx;
	size[rx] += ry;
}

Edge :: struct {
	v, w: s64;
}

Graph :: struct {
	offsets: [..] s64;
	neighbors: [..] s64;
}

graph_free :: inline (g: Graph) {
	array_free(g.offsets);
	array_free(g.neighbors);
}

degree :: inline (g: Graph, v: s64) -> s64 {
	if v >= g.offsets.count then return 0;
	return
		(ifx v+1 < xx g.offsets.count
		then g.offsets[v+1]
		else xx g.neighbors.count)
		- g.offsets[v];
}

num_vertices :: inline (g: Graph) -> s64 {
	return g.offsets.count;
}

num_edges :: inline (g: Graph) -> s64 {
	return g.neighbors.count;
}

edge_list_to_offset_array :: (edges: [] Edge) -> Graph {
	g: Graph;
	for e: edges {
		array_grow_to_contain_index(*g.offsets, e.v);
		array_grow_to_contain_index(*g.offsets, e.w);
		g.offsets[e.v] += 1;
	}
	for 0..g.offsets.count-2 {
		g.offsets[it+1] += g.offsets[it];
	}
	array_resize(*g.neighbors, edges.count);
	for e: edges {
		g.offsets[e.v] -= 1;
		g.neighbors[g.offsets[e.v]] = e.w;
	}
	return g;
}

bfs :: (g: *Graph, dist: [] s64, q: *[..] s64) {
	array_reserve(q, g.offsets.count);
	array_set_all(*dist, -1);
	for q.* {
		dist[it] = 0;
	}
	for v: q.* {
		dv := dist[v];
		for w: neighbors(g, v) {
			if dist[w] < 0 {
				dist[w] = dv+1;
				array_add(q, w);
			}
		}
	}
}

toposort :: (g: *Graph, indegs: *[..] s64) -> order: [] s64 {
	order: [..] s64;
	array_reset_keeping_memory(indegs);
	array_resize(indegs, num_vertices(g.*));
	array_reserve(*order, num_vertices(g.*));
	for :edges v, w: g {
		indegs.*[w] += 1;
	}
	for :vertices g {
		if indegs.*[it] == 0 then array_add(*order, it);
	}
	for v: order {
		for w: neighbors(g, v) {
			indegs.*[w] -= 1;
			if indegs.*[w] == 0 then array_add(*order, w);
		}
	}
	return order;
}

vertices :: (g: *Graph, body: Code, flags: For_Flags) #expand {
	assert(flags == 0, "flags make no sense for graphs");
	for `it: 0..num_vertices(g)-1 {
		#insert body;
	}
}

/*
for :edges v, w: g
iterates through all edges from v to w in g
*/
edges :: (g: *Graph, body: Code, flags: For_Flags) #expand {
	assert(flags == 0, "flags make no sense for graphs");
	for :vertices `it: g {
		for `it_index: neighbors(g, `it) {
			#insert body;
		}
	}
}

Neighbors_Iterator :: struct {
	g: Graph;
	v: s64;
}

neighbors :: inline (g: Graph, v: s64) -> Neighbors_Iterator {
	return .{ g, v };
}

for_expansion :: (using n: *Neighbors_Iterator, body: Code, flags: For_Flags) #expand {
	assert(flags == 0, "flags make no sense for graphs");
	for `it_index: 0..degree(g, v)-1 {
		`it := g.neighbors[g.offsets[v]+`it_index];
		#insert body;
	}
}

Heap :: struct(Element: Type, Priority: Type, given_comparison_function: (Priority, Priority) -> int = null) {
	Entry :: struct {
		elem: Element;
		prio: Priority;
	}
	entries: [..] Entry;
	#if given_comparison_function {
		comparison_function :: given_comparison_function;
	} else {
		comparison_function :: (a: Priority, b: Priority) -> int {
			return a - b;
		}
	}
}

heap_insert :: (using heap: *Heap, element: heap.Element, priority: heap.Priority) {
	idx := entries.count;
	array_add(*entries, .{ element, priority });
	while idx > 0 {
		parent := (idx-1) / 2;
		if comparison_function(entries[parent].prio, entries[idx].prio) <= 0 then break;
		swap(*entries[parent], *entries[idx]);
		idx = parent;
	}
}

heap_extract_min :: (using heap: *Heap) -> (element: heap.Element, priority: heap.Priority) {
	assert(entries.count > 0);
	swap(*entries[0], *entries[entries.count-1]);
	res := pop(*entries);
	idx := 0;
	child := 2*idx+1;
	while child < entries.count {
		if child+1 < entries.count && comparison_function(entries[child].prio, entries[child+1].prio) > 0 {
			child += 1;
		}
		if comparison_function(entries[idx].prio, entries[child].prio) <= 0 then break;
		swap(*entries[idx], *entries[child]);
		idx = child;
		child = 2*idx+1;
	}
	return res.elem, res.prio;
}

using #import "Basic";
using #import "File";
using #import "String";
