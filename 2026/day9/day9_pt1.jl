function print_data(data)
    for i in 1:length(data)
        for j in 1:length(data[1])
            print(data[i][j])
        end
        print('\n')
    end
end

function calculate_price(value, i, j)
    if value == '|'
        base_price = 2
    elseif value == '-'
        base_price = 3
    elseif value == 'F'
        base_price = 5
    elseif value == '7'
        base_price = 7
    elseif value == 'L'
        base_price = 11
    elseif value == 'J'
        base_price = 13
    else
        return 0
    end
    return base_price * (1 + i - 1 + (j - 1) * 1000)
end

function find_possible_options(data, i, j, n, m)
    if data[i][j] != '.'
        return Set{Char}()
    elseif i == 1 && j == 1
        return Set{Char}(['F'])
    elseif i == 1 && j == m
        return Set{Char}(['7'])
    elseif i == n && j == 1
        return Set{Char}(['L'])
    elseif i == n && j == m
        return Set{Char}(['J'])
    end

    above = '#'
    if i > 1
        above = data[i-1][j]
    end
    below = '#'
    if i < n
        below = data[i+1][j]
    end
    left = '#'
    if j > 1
        left = data[i][j-1]
    end
    right = '#'
    if j < m
        right = data[i][j+1]
    end

    possible_options = Set{Char}(['|', '-', 'F', '7', 'J', 'L'])
    if above ∈ ['|', 'F', '7']
        setdiff!(possible_options, '-', 'F', '7')
    elseif above ∈ ['#', '-', 'J', 'L']
        setdiff!(possible_options, '|', 'J', 'L')
    end
    if below ∈ ['|', 'J', 'L']
        setdiff!(possible_options, '-', 'J', 'L')
    elseif below ∈ ['#', '-', 'F', '7']
        setdiff!(possible_options, '|', 'F', '7')
    end
    if left ∈ ['-', 'F', 'L']
        setdiff!(possible_options, '|', 'F', 'L')
    elseif left ∈ ['#', '|', '7', 'J']
        setdiff!(possible_options, '-', '7', 'J')
    end
    if right ∈ ['-', '7', 'J']
        setdiff!(possible_options, '|', '7', 'J')
    elseif right ∈ ['#', '|', 'F', 'L']
        setdiff!(possible_options, '-', 'F', 'L')
    end

    return possible_options
end

function solve!(data, n, m)
    clean = false
    while !clean
        clean = true
        for i in 1:n, j in 1:m
            options = find_possible_options(data, i, j, n, m)
            if length(options) == 1
                data[i][j] = first(options)
                clean = false
            end
        end
        # print_data(data)
    end
end

function main()
    data = Vector{Vector{Char}}()
    open("2026/day9/input.txt", "r") do file
        for line in eachline(file)
            push!(data, collect(line))
        end
    end
    # print_data(data)
    n = length(data)
    m = length(data[1])
    @time solve!(data, n, m)

    # count price
    total_price = 0
    for i in 1:n, j in 1:m
        total_price += calculate_price(data[i][j], i, j)
    end

    @show total_price

end

main()