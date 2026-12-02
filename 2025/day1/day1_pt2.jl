function num_turnarounds(head, offset)
    if offset < 0
        offset = -offset
        head = 100 - head
    end

    # assume offset > 0
    next_turnaround = cld(head, 100) * 100 # 0 -> 100; 99 -> 100; 100 -> 200;

    # head = 99; offset = 2; next_turnaround = 100
    if (head + offset) >= next_turnaround
        num_turnarounds = head ∉ (0, 100) ? 1 : 0
        offset -= next_turnaround - head  # offset = 1
        return num_turnarounds + fld(offset, 100)
    else
        return 0
    end
end

function main()
    lrs = Bool[]  # true - l; false - r
    numbers = Int[]

    open("2025/day1/input.txt", "r") do file
        for line in eachline(file)
            if line[1] ∉ ('R', 'L')
                println(line)
                exit(1)
            end
            push!(lrs, line[1] == 'L')
            push!(numbers, parse(Int, line[2:end]))
        end
    end

    head = 50
    result = 0
    for i in eachindex(lrs)
        offset = (lrs[i] ? -1 : 1) * numbers[i]
        num_turnarounds_ = num_turnarounds(head, offset)
        result += num_turnarounds_
        # println("head before trunc: $head, offset: $offset, found: $num_turnarounds_")

        head += offset
        head = (head + 100 * cld(abs(head), 100)) % 100
    end
    @show result
end

main()
