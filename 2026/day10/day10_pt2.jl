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

function bfs_distances_to_end!(puzzle, n, m, i, j, distances_to_end)
    unexplored::Vector{Tuple{Int,Int,Int}} = [(i, j, 0)]

    while length(unexplored) > 0
        i, j, price = popfirst!(unexplored)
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
            bfs_distances_to_end!(puzzle, n, m, i, j, distances_to_end)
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

function estimate_score(new_positions, distances_to_end)
    diff_score = 0

    for (inew, jnew) in new_positions
        new_score = distances_to_end[(inew, jnew)]
        diff_score = max(diff_score, new_score)
    end
    return diff_score
end

function solve(puzzle, distances_to_end)
    robots = locate_robots(puzzle)
    num_robots = length(robots)

    unexplored = PriorityQueue{NTuple{num_robots,Tuple{Int,Int}},Int}()  # robots, astar
    enqueue!(unexplored, robots, 0)
    explored_scores = Dict{NTuple{num_robots,Tuple{Int,Int}},Int}()  # robots -> num_steps
    explored_scores[robots] = 0

    iter = 1

    while length(unexplored) > 0
        robots = dequeue!(unexplored)

        price = explored_scores[robots]
        # print_robots(puzzle, robots)

        if are_robots_parked(puzzle, robots)
            println("Found answer on iter $(iter): $(price)")
            return price
        end

        for direction in (1, 2, 3, 4)
            new_position = move_robots(puzzle, robots, direction)
            new_price = price + 1

            old_price = get(explored_scores, new_position, typemax(Int))

            if new_price >= old_price
                continue
            end

            delta_score = estimate_score(new_position, distances_to_end)
            explored_scores[new_position] = new_price
            unexplored[new_position] = delta_score + new_price
        end
        iter += 1
    end
    throw(ArgumentError("Solution not found."))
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
        total_price *= price
    end
    @show total_price
end

@time main()