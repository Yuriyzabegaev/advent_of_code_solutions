function print_puzzle(puzzle)
    for line in puzzle
        println(String(line))
    end
    println()
end

function bfs(puzzle, n, m, i, j)
    unexplored::Vector{Tuple{Int,Int,Int}} = [(i, j, 0)]
    explored = Set{Tuple{Int,Int}}()

    while length(unexplored) > 0
        i, j, price = popfirst!(unexplored)
        current = puzzle[i][j]
        if current == 'S'
            return price
        elseif current == '#'
            continue
        end
        push!(explored, (i, j))
        if i - 1 > 0 && (i - 1, j) ∉ explored
            push!(unexplored, (i - 1, j, price + 1))
        end
        if i + 1 <= n && (i + 1, j) ∉ explored
            push!(unexplored, (i + 1, j, price + 1))
        end
        if j - 1 > 0 && (i, j - 1) ∉ explored
            push!(unexplored, (i, j - 1, price + 1))
        end
        if j + 1 <= m && (i, j + 1) ∉ explored
            push!(unexplored, (i, j + 1, price + 1))
        end
    end
    throw(Exception("Solution not found."))
end

function solve(puzzle)
    # Locate start point.
    n = length(puzzle)
    m = length(puzzle[1])
    price = 0
    for i in 1:n, j in 1:m
        if puzzle[i][j] == '@'
            price += bfs(puzzle, n, m, i, j)
        end
    end
    return price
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

    price = 1
    for (i, puzzle) in enumerate(puzzles)
        # print_puzzle(puzzle)
        # @show i, solve(puzzle)
        price *= solve(puzzle)
    end
    @show price
end

main()