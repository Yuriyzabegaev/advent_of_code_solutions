using Plots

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

function solve(instructions, xorig, instruction_index, cache)
    if instruction_index == length(instructions) + 1
        return xorig
    end

    cached_result = get(cache, (instruction_index, xorig), nothing)
    if cached_result !== nothing
        return cached_result
    end

    instruction = instructions[instruction_index]

    if isa(instruction, Add)
        if instruction.cond !== nothing && !check_condition(xorig, instruction.cond)
            x = xorig
        else
            x = xorig + instruction.val
        end
    elseif isa(instruction, RSub)
        if instruction.cond !== nothing && !check_condition(xorig, instruction.cond)
            x = xorig
        else
            x = instruction.val - xorig
        end
    else
        throw(ArgumentError("Unknown instruction."))
    end

    x = solve(instructions, x, instruction_index + 1, cache)

    cache[(instruction_index, xorig)] = x
    return x
end

function solve_inverse(instructions, xs, instruction_index, cache)
    if instruction_index == 0
        return xs
    end

    instruction = instructions[instruction_index]
    for val in copy(xs)
        if isa(instruction, Add)
            if instruction.cond === nothing
                pop!(xs, val)
            end
            push!(xs, val - instruction.val)
        elseif isa(instruction, RSub)
            if instruction.cond === nothing
                pop!(xs, val)
            end
            push!(xs, instruction.val - val)
        else
            throw(ArgumentError("Unknown instruction."))
        end
    end

    minval = minimum(xs)
    empty!(xs)
    push!(xs, minval)

    # filter!(x -> solve(instructions, x, instruction_index, cache) == 2026, xs)
    # filter!(p -> p.first[1] < instruction_index + 1, cache)

    println("$(instruction_index) instructions left, $(length(xs)) possibilities.")
    results = solve_inverse(instructions, xs, instruction_index - 1, cache)
    return results
end

function main()
    instructions = Vector{Union{Add,RSub}}()
    open("2026/day11/test_input.txt", "r") do file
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
    # solve(instructions, 412)

    cache = Dict{Tuple{Int,Int64},Int64}()
    x = 405:515
    # x = 300:600
    # x = 100:1000
    # x = 1:1000
    # x = -10000:10000
    # x = -1_100_000:-1_000_000
    y = [solve(instructions, x, 1, cache) for x in x]

    p = plot(x, y,
        linewidth=2)
    plot!(p, x, [2026 for x in x])
    display(p)


    # values = Set{Int64}(2026)
    # results = solve_inverse(instructions, values, length(instructions), cache)
    # @show length(results)
    # @show results
end

main()