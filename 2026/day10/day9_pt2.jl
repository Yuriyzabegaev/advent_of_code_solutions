function print_puzzle(puzzle)
    for line in puzzle
        println(String(line))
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
        distances_to_end[(i, j)] = log(price)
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
    distances_to_end = Dict{Tuple{Int,Int},Float32}()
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
function move_robots!(puzzle, robots, direction)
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
        puzzle[i][j] = 'x'
        puzzle[inew][jnew] = '@'
    end
end

function solve(puzzle, distances_to_end)
    n = length(puzzle)
    m = length(puzzle[1])

    # Locate start point.
    robots = Vector{Tuple{Int,Int}}()
    for i in 1:n, j in 1:m
        if puzzle[i][j] == '@'
            push!(robots, (i, j))
        end
    end

    price = 0

    while !are_robots_parked(puzzle, robots)
        im1_diff_score = ip1_diff_score = jm1_diff_score = jp1_diff_score = 0
        for (i, j) in robots
            current_score = distances_to_end[(i, j)]
            im1_score = ip1_score = jm1_score = jp1_score = current_score
            if i > 0 && puzzle[i-1][j] != '#'
                im1_score = distances_to_end[(i-1, j)]
            end
            if i <= n && puzzle[i+1][j] != '#'
                ip1_score = distances_to_end[(i+1, j)]
            end
            if j > 0 && puzzle[i][j-1] != '#'
                jm1_score = distances_to_end[(i, j-1)]
            end
            if j <= m && puzzle[i][j+1] != '#'
                jp1_score = distances_to_end[(i, j+1)]
            end

            im1_diff_score += im1_score - current_score
            ip1_diff_score += ip1_score - current_score
            jm1_diff_score += jm1_score - current_score
            jp1_diff_score += jp1_score - current_score
            # im1_diff_score = max(im1_score - current_score, im1_diff_score)
            # ip1_diff_score = max(ip1_score - current_score, ip1_diff_score)
            # jm1_diff_score = max(jm1_score - current_score, jm1_diff_score)
            # jp1_diff_score = max(jp1_score - current_score, jp1_diff_score)
        end

        direction = argmin((im1_diff_score, ip1_diff_score, jm1_diff_score, jp1_diff_score))
        move_robots!(puzzle, robots, direction)
        print_puzzle(puzzle)
        price += 1
    end
    return price
end

function main()
    puzzles = Vector{Vector{Vector{Char}}}()
    open("2026/day10/test_input.txt", "r") do file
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

    price = 1
    for (i, puzzle) in enumerate(puzzles)
        print_puzzle(puzzle)
        distances_to_end = map_distances_to_end(puzzle)
        price *= solve(puzzle, distances_to_end)
    end
    @show price
end

main()