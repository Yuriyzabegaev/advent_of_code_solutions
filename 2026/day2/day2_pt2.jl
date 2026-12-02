function main()
    frequencies = Dict{Char,Int}()

    offsets = Dict(
        'r' => 0,
        'v' => 1,
        'b' => 2,
        'g' => 3,
        'y' => 4,
        'o' => 5,
    )

    program = ""
    open("2026/day2/input.txt", "r") do file
        for line in eachline(file)
            program = line
        end
    end
    println(program)

    for c in program
        frequencies[c] = get!(frequencies, c, 0) + 1
    end

    total_steps = 0
    last_found = 'r'
    for c in "rvbgyo"
        num_c = get(frequencies, c, 0)
        @show c, num_c
        if num_c > 0
            total_steps += num_c * 6 - (offsets[c] - offsets[last_found])
            last_found = c
        end
    end

    return total_steps

end

main()
