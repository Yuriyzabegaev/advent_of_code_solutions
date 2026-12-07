using SparseArrays
using LinearAlgebra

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

struct Pair
    lower::String
    upper::String
end

const Instruction = Union{Location,Direction,Between}


function main()
    primary_data = Vector{Tuple{String,Instruction}}()
    seen_keys = Set{String}()
    open("2026/day7/input.txt", "r") do file
        for line in eachline(file)
            match_location = match(r"([a-zA-Z]+) is at (\d+),(\d+)", line)
            if match_location !== nothing
                push!(
                    primary_data,
                    (
                        String(match_location.captures[1]),
                        Location(
                            parse(Int, match_location.captures[2]),
                            parse(Int, match_location.captures[3])
                        )
                    )
                )
                push!(seen_keys, match_location.captures[1])
                continue
            end
            match_direction = match(r"([a-zA-Z]+) is ([+\-]\d+),([+\-]\d+) from ([a-zA-Z]+)", line)
            if match_direction !== nothing
                push!(
                    primary_data,
                    (
                        String(match_direction.captures[1]),
                        Direction(
                            match_direction.captures[4],
                            parse(Int, match_direction.captures[2]),
                            parse(Int, match_direction.captures[3])
                        )
                    )
                )
                push!(seen_keys, match_direction.captures[1])
                push!(seen_keys, match_direction.captures[4])
                continue
            end
            match_between = match(r"([a-zA-Z]+) is between ([a-zA-Z]+) and ([a-zA-Z]+)", line)
            if match_between !== nothing
                push!(
                    primary_data,
                    (
                        String(match_between.captures[1]),
                        Between(
                            match_between.captures[2], match_between.captures[3]
                        )
                    )
                )
                push!(seen_keys, match_between.captures[1])
                push!(seen_keys, match_between.captures[2])
                push!(seen_keys, match_between.captures[3])
                continue
            end
            throw(ArgumentError("Couldn't parse input: $line"))
        end
    end
    @show length(primary_data), length(seen_keys)

    keys_to_columns = Dict(x => i for (i, x) in enumerate(seen_keys))
    # # @show keys_to_columns

    columns = Int[]
    rows = Int[]
    data = Float64[]
    rhs_x = Float64[]
    rhs_y = Float64[]
    for (row_idx, (row_node, instruction)) in enumerate(primary_data)
        if instruction isa Location
            # z = val
            push!(data, 1)
            push!(columns, keys_to_columns[row_node])
            push!(rows, row_idx)
            push!(rhs_x, instruction.x)
            push!(rhs_y, instruction.y)
        elseif instruction isa Direction
            # z_new - z_old = diff
            push!(data, 1, -1)
            push!(columns, keys_to_columns[row_node], keys_to_columns[instruction.from])
            push!(rhs_x, instruction.x)
            push!(rhs_y, instruction.y)
            push!(rows, row_idx, row_idx)
        elseif instruction isa Between
            # z_new - 0.5 z_first - 0.5 z_second = 0
            push!(data, 1, -0.5, -0.5)
            push!(columns, keys_to_columns[row_node], keys_to_columns[instruction.first], keys_to_columns[instruction.second])
            push!(rhs_x, 0)
            push!(rhs_y, 0)
            push!(rows, row_idx, row_idx, row_idx)
        else
            throw(ArgumentError("Unknown instruction."))
        end
    end

    A = sparse(rows, columns, data)

    @show idx_answer = keys_to_columns["X"]

    # N = nullspace(Matrix(A))
    # @show N[idx_answer, :]
    # N.size

    res_x = A \ rhs_x
    res_y = A \ rhs_y

    # # res

    @show norm(A * res_x - rhs_x)
    @show norm(A * res_y - rhs_y)

    @show res_x[idx_answer], res_y[idx_answer]
    # print(res_y)
end

main()