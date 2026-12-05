Button_Kind :: enum {
	DIGIT;
	MULT;
	DIV;
	SUBST;
	OCT;
	BKSP;
}

Button :: struct {
	kind: Button_Kind;
	x, y: u8;
}

main :: () {
	input := read_entire_file("input.txt");
	buttons := parse_input(input);

	reachable: [10000] bool;
	for btn1: buttons {
		num1 := eval_button(0, btn1);
		reachable[num1] = true;
		for btn2: buttons {
			num2 := eval_button(num1, btn2);
			reachable[num2] = true;
			for btn3: buttons {
				num3 := eval_button(num2, btn3);
				reachable[num3] = true;
			}
		}
	}
	queue: [..] u64;
	sum: u64 = 0;
	for reachable {
		if it {
			sum += xx it_index;
			array_add(*queue, xx it_index);
		}
	}
	print("%\n", sum);
	while queue {
		value := pop(*queue);
		for btn: buttons {
			new_val := eval_button(value, btn);
			if new_val > 9999 then continue;
			if !reachable[new_val] {
				reachable[new_val] = true;
				sum += new_val;
				array_add(*queue, new_val);
			}
		}
	}
	print("%\n", sum);
}

eval_button :: (value: u64, button: Button) -> new_value: u64 {
	if #complete button.kind == {
		case .DIGIT; return value*10 + button.x;
		case .BKSP;  return value/10;
		case .MULT;  return value*button.x;
		case .DIV;   return value/button.x;
		case .SUBST;
			if value == 0 && button.x == 0 then return xx button.y;
			res: u64 = 0;
			power: u64 = 1;
			while value > 0 {
				digit := value % 10;
				res += power * ifx digit == button.x then button.y else digit;
				power *= 10;
				value /= 10;
			}
			return res;
		case .OCT;
			res: u64 = 0;
			power: u64 = 1;
			while value > 0 {
				digit := value % 8;
				res += power * digit;
				power *= 10;
				value /= 8;
			}
			return res;
	}
}

parse_input :: (input: string) -> [..] Button {
	found, word, input := split_from_left_by_any(input, " \n");
	buttons: [..] Button;
	while found {
		assert(word[0] == "[");
		btn: Button;
		num_index := 1;
		if word[1] == {
			case "*"; btn.kind = .MULT; num_index = 2;
			case "/"; btn.kind = .DIV;  num_index = 2;
			case "o"; btn.kind = .OCT;  num_index = -1;
			case "b"; btn.kind = .BKSP; num_index = -1;
			case "0"; #through;
			case "1"; #through;
			case "2"; #through;
			case "3"; #through;
			case "4"; #through;
			case "5"; #through;
			case "6"; #through;
			case "7"; #through;
			case "8"; #through;
			case "9";
				if word[2] == "-" {
					assert(word[3] == ">");
					btn.kind = .SUBST;
					btn.y = word[4] - "0";
				} else {
					btn.kind = .DIGIT;
				}
			case; assert(false, "invalid button");
		}
		if num_index >= 0 {
			num, ok, rest := to_integer(slice(word, num_index, word.count - num_index));
			btn.x = xx num;
		}
		array_add(*buttons, btn);
		found, word, input = split_from_left_by_any(input, " \n");
	}
	return buttons;
}

#import "Basic";
#import "File";
#import "String";
