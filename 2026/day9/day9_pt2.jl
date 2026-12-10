function print_data(data)
    for i in 1:length(data)
        for j in 1:length(data[1])
            print(data[i][j])
        end
        print('\n')
    end
end

function calculate_total_price(data)
    price = 0
    for i in 1:length(data), j in 1:length(data[1])
        price += calculate_price(data[i][j], i, j)
    end
    return price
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
    elseif value == '.'
        base_price = 17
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

function fill_no_guess!(data, n, m)
    clean = false
    while !clean
        clean = true
        count_backtrack = 0
        count_clean = 0
        for i in 1:n, j in 1:m
            options = find_possible_options(data, i, j, n, m)
            if length(options) == 1
                data[i][j] = first(options)
                clean = false
            end
            if length(options) > 1
                count_backtrack += 1
            else
                count_clean += 1
            end
        end
        # @show count_clean, count_backtrack
        # print_data(data)
    end
end

function test_success(data, seen_bad_fields)
    count = count_dots(data)
    # @show count, length(seen_bad_fields)
    return count == 0
end

function count_dots(data)
    return sum(row -> sum(x -> x == '.', row), data)
end

function fill_backtrack(data_original, n, m, recursion_count, seen_bad_fields)
    if calculate_total_price(data_original) ∈ seen_bad_fields
        # @show "hit bad"
        return data_original, false
    end
    # @show recursion_count
    data = deepcopy(data_original)
    fill_no_guess!(data, n, m)
    if test_success(data, seen_bad_fields)
        return data, is_fully_connected(data, n, m)
    end
    # need to backtrack
    for i in 1:n, j in 1:m
        if data[i][j] != '.'
            continue
        end

        options = find_possible_options(data, i, j, n, m)
        for option in options
            data[i][j] = option
            result, success = fill_backtrack(data, n, m, recursion_count+1, seen_bad_fields)
            if success
                return result, success
            end
        end
        push!(seen_bad_fields, calculate_total_price(data_original))
        data[i][j] = '.'
    end
    return data, false

end


function is_fully_connected(data, n, m)
    count_obstackles = sum(row -> sum(x -> x == '#', row), data)
    expected_count = n * m - count_obstackles

    count = 1
    i_prev = 1
    j_prev = 1
    i = 2
    j = 1
    while !(i == 1 && j == 1)
        count += 1
        current = data[i][j]
        i_new = i
        j_new = j
        if current == '-'
            j_new += j - j_prev
        elseif current == '|'
            i_new += i - i_prev
        elseif current == 'F'
            if i == i_prev
                i_new += 1
            else
                j_new += 1
            end
        elseif current == '7'
            if i == i_prev
                i_new += 1
            else
                j_new -= 1
            end
        elseif current == 'L'
            if i == i_prev
                i_new -= 1
            else
                j_new += 1
            end
        elseif current == 'J'
            if i == i_prev
                i_new -= 1
            else
                j_new -= 1
            end
        else
            throw(ArgumentError("error $(i) $(j) $(i_prev), $(j_prev)"))
        end
        i_prev = i
        j_prev = j
        i = i_new
        j = j_new
        # println("($(i_prev), $j_prev)->($i, $j), $(count)")
        if count > expected_count
            throw("Stuck in a loop, expected_count: $expected_count")
        end
    end
    return count == expected_count
end


function main()
    data = Vector{Vector{Char}}()
    open("2026/day9/test_input.txt", "r") do file
        for line in eachline(file)
            push!(data, collect(line))
        end
    end
    # print_data(data)

    n = length(data)
    m = length(data[1])

    recursion_count = 0
    seen_bad_fields = Set{Int}()

    data, success = fill_backtrack(data, n, m, recursion_count, seen_bad_fields)
    if !success
        throw(ArgumentError)
    end

    print_data(data)

    # count price
    @show calculate_total_price(data)

    @show is_fully_connected(data, n, m)


end

main()


# 6 stones, 24 total, 18 good