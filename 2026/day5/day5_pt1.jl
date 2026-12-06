struct Number
    val::Int
end

struct Multiply
    by::Int
end

struct Divide
    by::Int
end

struct Shift
    from::Char
    to::Char
end

struct Oct
end

struct Bksp
end

const Command = Union{Number,Multiply,Divide,Shift,Oct,Bksp}

function do_combination(commands::Vector{Command}, order::Vector{Int})
    current_screen = 0
    for command_idx in order
        command = commands[command_idx]
        if command isa Number
            current_screen = current_screen * 10 + command.val
        elseif command isa Multiply
            current_screen *= command.by
        elseif command isa Divide
            current_screen = div(current_screen, command.by)
        elseif command isa Shift
            result = 0

            for c in string(current_screen)
                if c == command.from
                    c = command.to
                end
                result = result * 10 + parse(Int, c)
            end
            current_screen = result
        elseif command isa Oct
            current_screen = parse(Int, string(current_screen, base=8))
        elseif command isa Bksp
            current_screen = div(current_screen, 10)
        end
    end
    return current_screen
end

function main()
    commands = Command[]
    open("2026/day5/input.txt", "r") do file
        for (i, line) in enumerate(eachline(file))
            for command in split(line)
                regex_number = match(r"\[(\d)\]", command)
                if regex_number !== nothing
                    push!(commands, Number(parse(Int, regex_number.captures[1])))
                    continue
                end
                regex_multiply = match(r"\[\*(\d)\]", command)
                if regex_multiply !== nothing
                    push!(commands, Multiply(parse(Int, regex_multiply.captures[1])))
                    continue
                end
                regex_divide = match(r"\[/(\d)\]", command)
                if regex_divide !== nothing
                    push!(commands, Divide(parse(Int, regex_divide.captures[1])))
                    continue
                end
                regex_shift = match(r"\[(\d)->(\d)\]", command)
                if regex_shift !== nothing
                    push!(
                        commands,
                        Shift(
                            regex_shift.captures[1][1],
                            regex_shift.captures[2][1]
                        )
                    )
                    continue
                end
                if command == "[oct]"
                    push!(commands, Oct())
                    continue
                end
                if command == "[bksp]"
                    push!(commands, Bksp())
                    continue
                end
                exit(1)
            end
        end
    end
    @show commands

    values = range(1, length(commands))
    # @show values
    unique_results = Set{Int}()
    for order in Iterators.product(values, values, values)
        push!(unique_results, do_combination(commands, collect(order)))
    end

    # @show sort!(collect(unique_results))
    sum(unique_results)
end

main()