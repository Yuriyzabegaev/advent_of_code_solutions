function main()
    distance_from_r = Dict(
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
    )

    program = ""
    open("2026/day2/input.txt", "r") do file
        for line in eachline(file)
            program = line
        end
    end
    println(program)

    total_steps = 0
    position = 'r'
    for c in program[1:end]
        step = distance_from_r[c] - distance_from_r[position]
        if step <= 0
            step = 6 + step
        end
        total_steps += step
        position = c
    end
    return total_steps

end

main()
