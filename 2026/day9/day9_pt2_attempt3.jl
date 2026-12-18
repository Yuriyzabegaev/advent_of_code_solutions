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
    elseif value == '.'
        throw(ArgumentError("$i, $j is a dot."))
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

function solve_bt!(data, n, m, i, j, bt_budget)
    if bt_budget < 1 || data[i][j] != '.'
        return true
    end

    options = find_possible_options(data, i, j, n, m)
    if length(options) == 1
        data[i][j] = first(options)
        loop_found = detect_loop(data, n, m, i, j, 10)
        if loop_found
            data[i][j] = '.'
            return true
        end

        return false
    end

    if bt_budget == 1
        return true
    end

    # only 2 options
    options_statuses = Vector{String}()
    for option in options
        data[i][j] = option
        next_coords = next_detection(data, n, m, i, j)
        if next_coords === nothing
            push!(options_statuses, "maybe not bad idea")
            continue
        end
        inext, jnext = next_coords

        lookahead_options = find_possible_options(data, inext, jnext, n, m)
        if length(lookahead_options) == 1
            data[inext][jnext] = first(lookahead_options)
            loop_detected = detect_loop(data, n, m, i, j, 1000)
            if loop_detected
                push!(options_statuses, "definitely bad idea")
            else
                push!(options_statuses, "maybe not bad idea")
            end
            data[inext][jnext] = '.'
        elseif length(lookahead_options) == 0
            push!(options_statuses, "definitely bad idea")
        else
            push!(options_statuses, "maybe not bad idea")
        end
    end

    if sum(x -> x == "maybe not bad idea", options_statuses) != 1
        data[i][j] = '.'
        return true
    end

    for (option, status) in zip(options, options_statuses)
        if status == "maybe not bad idea"
            data[i][j] = option
            break
        end
    end
    return false
end

function solve!(data, n, m, bt_budget)
    clean = false
    while !clean
        clean = true
        for i in 1:n, j in 1:m
            # print_data(data)
            # println()
            clean *= solve_bt!(data, n, m, i, j, bt_budget)
        end
    end
end

function detect_loop(data, n, m, i, j, max_path)
    current = data[i][j]
    iprev = i
    jprev = j
    if current ∈ ('|', 'L', 'J')
        iprev = i - 1
    elseif current ∈ ('-', '7')
        jprev = j - 1
    elseif current == 'F'
        jprev = j + 1
    else
        throw(ArgumentError("Could not do loop detection with $(current)"))
    end
    return is_cycle(data, iprev, jprev, i, j, max_path, m)
end

function is_cycle(data::Vector, i_prev::Int, j_prev::Int, i::Int, j::Int, max_path::Int, m::Int)
    istart = i
    jstart = j
    for path in 0:max_path
        current = data[i][j]
        if current == '.'
            break
        end
        if (path > 0) && (i == istart) && (j == jstart)
            return true
        end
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
            throw(ArgumentError("error ($(i_prev) $(j_prev)) -> ($(i), $(j))"))
        end
        i_prev = i
        j_prev = j
        i = i_new
        j = j_new
    end
    return false
end

function next_detection(data, n, m, i, j)
    current = data[i][j]
    if current == '|'
        paths = ((i - 1, j), (i + 1, j))
    elseif current == '-'
        paths = ((i, j - 1), (i, j+1))
    elseif current == 'L'
        paths = ((i - 1, j), (i, j + 1))
    elseif current == '7'
        paths = ((i + 1, j), (i, j - 1))
    elseif current == 'J'
        paths = ((i - 1, j), (i, j - 1))
    elseif current == 'F'
        paths = ((i + 1, j), (i, j + 1))
    else
        throw(ArgumentError("Could not do loop detection with $(current)"))
    end

    found = 0
    for (inext, jnext) in paths
        if inext == 0 || jnext == 0 || inext > n || jnext > m
            continue
        end

        if data[inext][jnext] == '.'
            found += 1
        end
    end
    if found > 1
        return nothing
    elseif found == 0
        throw(ArgumentError("$(found) ways are open, which way should I go?"))
    end
    for (inext, jnext) in paths
        if data[inext][jnext] == '.'
            return inext, jnext
        end
    end
    throw(ArgumentError("Unreachable"))
end

function main()
    data = Vector{Vector{Char}}()
    open("2026/day9/input.txt", "r") do file
        for line in eachline(file)
            push!(data, collect(line))
        end
    end
    n = length(data)
    m = length(data[1])
    solve!(data, n, m, 1)
    # print_data(data)

    solve!(data, n, m, 2)
    # print_data(data)

    # count price
    total_price = 0
    for i in 1:n, j in 1:m
        total_price += calculate_price(data[i][j], i, j)
    end

    @show total_price

end

@time main()