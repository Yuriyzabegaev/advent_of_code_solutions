function main()
    data = Dict{Int,Int}()

    open("input.txt", "r") do file
        for line in eachline(file)
            num = parse(Int, line)
            data[num] = get!(data, num, 0) + 1
        end
    end

    pairs = Tuple{Int,Int}[]

    for (key, value) in data
        push!(pairs, (key, value))
        # println(key, " => ", value)
    end

    sort!(pairs, by=last, rev=false)

    # for (key, value) in pairs
    #     println(key, " => ", value)
    # end

    println(pairs[1][1] * pairs[2][1] * pairs[3][1])
end

main()