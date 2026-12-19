struct Gt
    other::Int64
end

struct Lt
    other::Int64
end

struct Add
    val::Int64
    cond::Union{Gt,Lt,Nothing}
end

struct RSub
    val::Int64
    cond::Union{Gt,Lt,Nothing}
end

function check_condition(x, cond)
    if isa(cond, Gt)
        return x > cond.other
    elseif isa(cond, Lt)
        return x < cond.other
    end
    throw(ArgumentError("Unknown condition."))
end

function solve(instructions, x)
    for instruction in instructions
        if isa(instruction, Add)
            if instruction.cond !== nothing && !check_condition(x, instruction.cond)
                continue
            end
            x = x + instruction.val
        elseif isa(instruction, RSub)
            if instruction.cond !== nothing && !check_condition(x, instruction.cond)
                continue
            end
            x = instruction.val - x
        else
            throw(ArgumentError("Unknown instruction."))
        end
    end
    return x
end

function main()
    instructions = Vector{Union{Add,RSub}}()
    open("2026/day11/input.txt", "r") do file
        for line in eachline(file)
            matches_add = match(r"acc = acc \+ (\-?\d+)(?: if acc ([><]) (\-?\d+))?", line)
            if matches_add !== nothing
                val = parse(Int64, matches_add.captures[1])
                if matches_add.captures[2] !== nothing
                    greater = matches_add.captures[2] == ">"
                    other = parse(Int64, matches_add.captures[3])
                    if greater
                        push!(instructions, Add(val, Gt(other)))
                    else
                        push!(instructions, Add(val, Lt(other)))
                    end
                else
                    push!(instructions, Add(val, nothing))
                end
                continue
            end

            matches_rsub = match(r"acc = (\-?\d+) - acc(?: if acc ([><]) (\-?\d+))?", line)
            if matches_rsub !== nothing
                val = parse(Int64, matches_rsub.captures[1])
                if matches_rsub.captures[2] !== nothing
                    greater = matches_rsub.captures[2] == ">"
                    other = parse(Int64, matches_rsub.captures[3])
                    if greater
                        push!(instructions, RSub(val, Gt(other)))
                    else
                        push!(instructions, RSub(val, Lt(other)))
                    end
                else
                    push!(instructions, RSub(val, nothing))
                end

                continue
            end

            throw(ArgumentError(line))

        end
    end
    println("read $(length(instructions)) instructions.")
    solve(instructions, 2026)
end

main()