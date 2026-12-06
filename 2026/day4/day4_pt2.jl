function work(line::String, num_probe::Int)
    if num_probe >= length(line)
        return length(line)
    end

    probe = fill('?', num_probe)
    for (i, c) in enumerate(line)
        position = ((i - 1) % num_probe) + 1
        if c == '?'
            continue
        end

        if probe[position] == '?'
            probe[position] = c
            continue
        end

        if probe[position] != c
            return work(line, num_probe + 1)
        end
    end
    return num_probe
end

function main()
    barcode = ""
    open("2026/day4/input.txt", "r") do file
        for (i, line) in enumerate(eachline(file))
            barcode *= line
        end
    end
    result = work(barcode, 1)
    @show result
    return result
end

main()
