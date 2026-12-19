using DataStructures

function print_puzzle(puzzle)
    for line in puzzle
        println(String(line))
    end
    println()
end

function print_robots(puzzle, robots)
    for (i, line) in enumerate(puzzle)
        for (j, c) in enumerate(line)
            if (i, j) ∉ robots
                print(c)
            else
                print('x')
            end
        end
        println()
    end
    println()
end

function dfs_distances_to_end!(puzzle, n, m, i, j, distances_to_end)
    unexplored::Vector{Tuple{Int,Int,Int}} = [(i, j, 0)]

    while length(unexplored) > 0
        i, j, price = pop!(unexplored)
        current = puzzle[i][j]
        if current == '#'
            continue
        end
        distances_to_end[(i, j)] = price
        if i - 1 > 0 && !haskey(distances_to_end, (i - 1, j))
            push!(unexplored, (i - 1, j, price + 1))
        end
        if i + 1 <= n && !haskey(distances_to_end, (i + 1, j))
            push!(unexplored, (i + 1, j, price + 1))
        end
        if j - 1 > 0 && !haskey(distances_to_end, (i, j - 1))
            push!(unexplored, (i, j - 1, price + 1))
        end
        if j + 1 <= m && !haskey(distances_to_end, (i, j + 1))
            push!(unexplored, (i, j + 1, price + 1))
        end
    end
end

function map_distances_to_end(puzzle)
    n = length(puzzle)
    m = length(puzzle[1])
    distances_to_end = Dict{Tuple{Int,Int},Int}()
    for i in 1:n, j in 1:m
        if puzzle[i][j] == 'S'
            dfs_distances_to_end!(puzzle, n, m, i, j, distances_to_end)
        end
    end
    return distances_to_end
end

function are_robots_parked(puzzle, robots)
    for (i, j) in robots
        if puzzle[i][j] != 'S'
            return false
        end
    end
    return true
end

# im1, ip1, jm1, jp1
function move_robots(puzzle, robots, direction)
    robots = collect(robots)
    for idx in eachindex(robots)
        i, j = robots[idx]
        inew = jnew = -1
        if direction == 1 && puzzle[i-1][j] != '#'
            inew, jnew = (i-1, j)
        elseif direction == 2 && puzzle[i+1][j] != '#'
            inew, jnew = (i+1, j)
        elseif direction == 3 && puzzle[i][j-1] != '#'
            inew, jnew = (i, j-1)
        elseif direction == 4 && puzzle[i][j+1] != '#'
            inew, jnew = (i, j+1)
        end
        if inew == -1
            continue
        end
        robots[idx] = (inew, jnew)
    end
    return Tuple(robots)
end

function locate_robots(puzzle)
    n = length(puzzle)
    m = length(puzzle[1])
    robots = Vector{Tuple{Int,Int}}()
    for i in 1:n, j in 1:m
        if puzzle[i][j] == '@'
            push!(robots, (i, j))
        end
    end
    return tuple(robots...)
end

function estimate_score(puzzle, n, m, positions, new_positions, distances_to_end)
    diff_score = 0
    # diff_score = typemax(Int)
    # diff_score = typemin(Int)

    for ((i, j), (inew, jnew)) in zip(positions, new_positions)
        current_score = distances_to_end[(i, j)]
        new_score = distances_to_end[(inew, jnew)]

        diff_score += (new_score - current_score)
        # diff_score = min(diff_score, new_score - current_score)
        # diff_score = max(diff_score, new_score)
    end
    return diff_score
end

function solve(puzzle, distances_to_end)
    n = length(puzzle)
    m = length(puzzle[1])
    robots = locate_robots(puzzle)
    num_robots = length(robots)

    custom_lt(a, b) = (a[1] < b[1]) || (a[1] == b[1] && a[2] < b[2])

    unexplored = PriorityQueue{NTuple{num_robots,Tuple{Int,Int}},Tuple{Int,Int}}(Base.Order.Lt(custom_lt))  # robots, score, num_steps
    enqueue!(unexplored, robots, (0, 0))
    explored_scores = Dict{NTuple{num_robots,Tuple{Int,Int}},Tuple{Int,Int}}()  # robots -> score, num_steps
    explored_scores[robots] = (0, 0)

    min_answer = typemax(Int)

    iter = 1

    while length(unexplored) > 0
        robots, (score, price) = popfirst!(unexplored)

        # print_robots(puzzle, robots)
        if price >= min_answer
            continue
        end

        if are_robots_parked(puzzle, robots)
            min_answer = min(min_answer, price)
            println("Found answer on iter $(iter): $(min_answer)")
            # return min_answer
            continue
        end

        for direction in (1, 2, 3, 4)
            new_position = move_robots(puzzle, robots, direction)
            new_price = price + 1
            if new_price >= min_answer
                continue
            end

            (old_score, old_price) = get(explored_scores, new_position, (typemax(Int), typemax(Int)))
            new_score = estimate_score(puzzle, n, m, robots, new_position, distances_to_end)

            if new_score >= old_score && new_price >= old_price
                continue
            end

            explored_scores[new_position] = (new_score, new_price)
            unexplored[new_position] = (new_score, new_price)
        end
        iter += 1
    end
    if min_answer == typemax(Int)
        throw(ArgumentError("Solution not found."))
    end
    println("Total iters: $(iter)")
    return min_answer
end

function main()
    puzzles = Vector{Vector{Vector{Char}}}()
    open("2026/day10/input.txt", "r") do file
        puzzle = Vector{Vector{Char}}()
        for line in eachline(file)
            if length(line) != 0
                push!(puzzle, collect(line))
            else
                push!(puzzles, puzzle)
                puzzle = empty(puzzle)
            end
        end
    end
    println("read $(length(puzzles)) maps.")

    total_price = 1
    for (i, puzzle) in enumerate(puzzles)
        # print_puzzle(puzzle)
        distances_to_end = map_distances_to_end(puzzle)
        price = solve(puzzle, distances_to_end)
        @show i, price
        total_price *= price
    end
    @show total_price
end

@time main()