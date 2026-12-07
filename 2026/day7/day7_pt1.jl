struct Location
    x::Int
    y::Int
end

struct Direction
    from::String
    x::Int
    y::Int
end

struct Between
    first::String
    second::String
end

const Instruction = Union{Location,Direction,Between}

function trace_position!(instructions::Dict{String,Instruction}, node::String)
    instruction = instructions[node]
    if instruction isa Location
        return instruction.x, instruction.y
    elseif instruction isa Direction
        from_x, from_y = trace_position!(instructions, instruction.from)
        new_x = from_x + instruction.x
        new_y = from_y + instruction.y
        instructions[node] = Location(new_x, new_y)
        return new_x, new_y
    elseif instruction isa Between
        first_x, first_y = trace_position!(instructions, instruction.first)
        second_x, second_y = trace_position!(instructions, instruction.second)
        new_x = Int((first_x + second_x) / 2)
        new_y = Int((first_y + second_y) / 2)
        instructions[node] = Location(new_x, new_y)
        return new_x, new_y
    end
    throw(ArgumentError("Unknown input."))
end

function main()
    instructions = Dict{String,Instruction}()
    open("2026/day7/input.txt", "r") do file
        for line in eachline(file)
            match_location = match(r"([a-zA-Z]+) is at (\d+),(\d+)", line)
            if match_location !== nothing
                instructions[match_location.captures[1]] = Location(
                    parse(Int, match_location.captures[2]),
                    parse(Int, match_location.captures[3])
                )
                continue
            end
            match_direction = match(r"([a-zA-Z]+) is ([+\-]\d+),([+\-]\d+) from ([a-zA-Z]+)", line)
            if match_direction !== nothing
                instructions[match_direction.captures[1]] = Direction(
                    match_direction.captures[4],
                    parse(Int, match_direction.captures[2]),
                    parse(Int, match_direction.captures[3])
                )
                continue
            end
            match_between = match(r"([a-zA-Z]+) is between ([a-zA-Z]+) and ([a-zA-Z]+)", line)
            if match_between !== nothing
                instructions[match_between.captures[1]] = Between(
                    match_between.captures[2], match_between.captures[3]
                )
                continue
            end
            throw(ArgumentError("Couldn't parse input: $line"))
        end
    end

    @show trace_position!(instructions, "SHOVEL")

    @show instructions

    return instructions["SHOVEL"].x, instructions["SHOVEL"].y

end

main()