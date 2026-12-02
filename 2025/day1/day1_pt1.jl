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

    # for i in eachindex(lrs)
    #     println(lrs[i], numbers[i])
    # end

    head = 50
    result = 0
    for i in eachindex(lrs)
        head += (lrs[i] ? -1 : 1) * numbers[i]

        head = (head + 100 * cld(abs(head), 100)) % 100
        # 1 -> 1; 99 -> 99; 100 -> 0; 101 -> 1; -1 -> 99; -100 -> 0; -101 -> 99

        # full_rots = cld(abs(head), 100) # 99 -> 1,  

        # if head < 0
        #     head = 100 + head
        # end
        # if head >= 100
        #     head = head % 100
        # end
        if head == 0
            result += 1
        end
        @show head
    end
    @show result
end

main()
