function sum_bad_ids(range_start, range_end)
    range_start = parse(Int, range_start)
    range_end = parse(Int, range_end)
    sum = 0
    # @show range_start, range_end
    for id in range_start:range_end
        id_str = string(id)
        if (length(id_str) % 2) != 0
            continue
        end
        mid = div(length(id_str), 2)
        is_bad_id = id_str[1:mid] == id_str[(mid+1):end]
        if is_bad_id
            sum += id
            # @show id_str
        end
    end
    return sum
end


function main()
    result = 0
    open("2025/day2/input.txt", "r") do file
        for line in eachline(file)
            for range_ in split(line, ',')
                range_start, range_end = split(range_, '-')
                result += sum_bad_ids(range_start, range_end)
            end
        end
    end
    return result
end

main()
