using StaticArrays
using Profile
using InteractiveUtils

function get_data(data, i, j, m)
    return data[1+(i-1)*m+(j-1)]
end

function set_data!(data, i, j, m, val)
    data[1+(i-1)*m+(j-1)] = val
end

function print_data(data, n, m)
    for i in 1:n
        for j in 1:m
            print(Char(get_data(data, i, j, m)))
        end
        print('\n')
    end
    print('\n')
end

function calculate_total_price(data, n, m)
    price = 0
    for i in 1:n, j in 1:m
        price += calculate_price(get_data(data, i, j, m), i, j)
    end
    return price
end

function calculate_price(value, i, j)
    if value == UInt8('|')
        base_price = 2
    elseif value == UInt8('-')
        base_price = 3
    elseif value == UInt8('F')
        base_price = 5
    elseif value == UInt8('7')
        base_price = 7
    elseif value == UInt8('L')
        base_price = 11
    elseif value == UInt8('J')
        base_price = 13
    else
        return 0
    end
    return base_price * (1 + i - 1 + (j - 1) * 1000)
end

# [UInt8('|'), UInt8('-'), UInt8('F'), UInt8('7'), UInt8('L'), UInt8('J')]

function find_possible_options(data::Vector{UInt8}, i::Int, j::Int, n::Int, m::Int)::SVector{6,Bool}
    Vline = SVector{6,Bool}(true, false, false, false, false, false)
    Hline = SVector{6,Bool}(false, true, false, false, false, false)
    F = SVector{6,Bool}(false, false, true, false, false, false)
    Seven = SVector{6,Bool}(false, false, false, true, false, false)
    L = SVector{6,Bool}(false, false, false, false, true, false)
    J = SVector{6,Bool}(false, false, false, false, false, true)
    NoOptions = SVector{6,Bool}(false, false, false, false, false, false)
    AllOptions = SVector{6,Bool}(true, true, true, true, true, true)

    if get_data(data, i, j, m) != UInt8('.')
        return NoOptions
    elseif i == 1 && j == 1
        return F
    elseif i == 1 && j == m
        return Seven
    elseif i == n && j == 1
        return L
    elseif i == n && j == m
        return J
    end

    above = UInt8('#')
    if i > 1
        above = get_data(data, i-1, j, m)
    end
    below = UInt8('#')
    if i < n
        below = get_data(data, i+1, j, m)
    end
    left = UInt8('#')
    if j > 1
        left = get_data(data, i, j-1, m)
    end
    right = UInt8('#')
    if j < m
        right = get_data(data, i, j+1, m)
    end

    possible_options = MArray(AllOptions)
    if above ∈ (UInt8('|'), UInt8('F'), UInt8('7'))
        possible_options .&= .!Hline .& .!F .& .!Seven
    elseif above ∈ (UInt8('#'), UInt8('-'), UInt8('J'), UInt8('L'))
        possible_options .&= .!Vline .& .!J .& .!L
    end
    if below ∈ (UInt8('|'), UInt8('J'), UInt8('L'))
        possible_options .&= .!Hline .& .!J .& .!L
    elseif below ∈ (UInt8('#'), UInt8('-'), UInt8('F'), UInt8('7'))
        possible_options .&= .!Vline .& .!F .& .!Seven
    end
    if left ∈ (UInt8('-'), UInt8('F'), UInt8('L'))
        possible_options .&= .!Vline .& .!F .& .!L
        # setdiff!(possible_options, UInt8('|'), UInt8('F'), UInt8('L'))
    elseif left ∈ (UInt8('#'), UInt8('|'), UInt8('7'), UInt8('J'))
        possible_options .&= .!Hline .& .!Seven .& .!J
        # setdiff!(possible_options, UInt8('-'), UInt8('7'), UInt8('J'))
    end
    if right ∈ (UInt8('-'), UInt8('7'), UInt8('J'))
        possible_options .&= .!Vline .& .!Seven .& .!J
        # setdiff!(possible_options, UInt8('|'), UInt8('7'), UInt8('J'))
    elseif right ∈ (UInt8('#'), UInt8('|'), UInt8('F'), UInt8('L'))
        possible_options .&= .!Hline .& .!F .& .!L
        # setdiff!(possible_options, UInt8('-'), UInt8('F'), UInt8('L'))
    end

    return possible_options
end

function letter_from_index(index)
    return (UInt8('|'), UInt8('-'), UInt8('F'), UInt8('7'), UInt8('L'), UInt8('J'))[index]
end

function solve_bt!(data, n, m, i, j, bt_budget)
    if bt_budget < 1 || get_data(data, i, j, m) != UInt8('.')
        return true
    end

    options = find_possible_options(data, i, j, n, m)
    if sum(options) == 1
        for (index, option) in enumerate(options)
            if !option
                continue
            end
            set_data!(data, i, j, m, letter_from_index(index))
            loop_found = detect_loop(data, n, m, i, j, 10)
            if loop_found
                set_data!(data, i, j, m, UInt8('.'))
                return true
            end
            break
        end
        return false
    end

    if bt_budget == 1
        return true
    end

    # true - maybe not bad idea, false - definitely bad idea.
    options_statuses = MVector{6,Bool}(false, false, false, false, false, false)
    for (index, option) in enumerate(options)
        if !option
            continue
        end

        set_data!(data, i, j, m, letter_from_index(index))
        next_coords = next_detection(data, n, m, i, j)
        if next_coords === nothing
            options_statuses[index] = true
            continue
        end
        inext, jnext = next_coords

        lookahead_options = find_possible_options(data, inext, jnext, n, m)
        num_lookahead_options = sum(lookahead_options)
        if num_lookahead_options == 1
            for (lookahead_idx, lookahead_opt) in enumerate(lookahead_options)
                if !lookahead_opt
                    continue
                end
                set_data!(data, inext, jnext, m, letter_from_index(lookahead_idx))
            end
            loop_detected = detect_loop(data, n, m, i, j, 1000)
            options_statuses[index] = !loop_detected
            set_data!(data, inext, jnext, m, UInt8('.'))
        elseif num_lookahead_options == 0
            options_statuses[index] = false
        else
            options_statuses[index] = true
        end
    end

    if sum(options_statuses) != 1
        set_data!(data, i, j, m, UInt8('.'))
        return true
    end

    for (option_idx, opt_status) in enumerate(options_statuses)
        if !opt_status
            continue
        end
        set_data!(data, i, j, m, letter_from_index(option_idx))
        break
    end

    return false
end


function solve!(data, n, m, bt_budget)
    clean = false
    while !clean
        clean = true
        for i in 1:n, j in 1:m
            # print_data(data, n, m)
            # println()
            clean *= solve_bt!(data, n, m, i, j, bt_budget)
        end
    end
end

function detect_loop(data, n, m, i, j, max_path)
    current = get_data(data, i, j, m)
    iprev = i
    jprev = j
    if current ∈ (UInt8('|'), UInt8('L'), UInt8('J'))
        iprev = i - 1
    elseif current ∈ (UInt8('-'), UInt8('7'))
        jprev = j - 1
    elseif current == UInt8('F')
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
        current = get_data(data, i, j, m)
        if current == UInt8('.')
            break
        end
        if (path > 0) && (i == istart) && (j == jstart)
            return true
        end
        i_new = i
        j_new = j
        if current == UInt8('-')
            j_new += j - j_prev
        elseif current == UInt8('|')
            i_new += i - i_prev
        elseif current == UInt8('F')
            if i == i_prev
                i_new += 1
            else
                j_new += 1
            end
        elseif current == UInt8('7')
            if i == i_prev
                i_new += 1
            else
                j_new -= 1
            end
        elseif current == UInt8('L')
            if i == i_prev
                i_new -= 1
            else
                j_new += 1
            end
        elseif current == UInt8('J')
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
    current = get_data(data, i, j, m)
    if current == UInt8('|')
        paths = ((i - 1, j), (i + 1, j))
    elseif current == UInt8('-')
        paths = ((i, j - 1), (i, j+1))
    elseif current == UInt8('L')
        paths = ((i - 1, j), (i, j + 1))
    elseif current == UInt8('7')
        paths = ((i + 1, j), (i, j - 1))
    elseif current == UInt8('J')
        paths = ((i - 1, j), (i, j - 1))
    elseif current == UInt8('F')
        paths = ((i + 1, j), (i, j + 1))
    else
        throw(ArgumentError("Could not do loop detection with $(current)"))
    end

    found = 0
    for (inext, jnext) in paths
        if inext == 0 || jnext == 0 || inext > n || jnext > m
            continue
        end

        if get_data(data, inext, jnext, m) == UInt8('.')
            found += 1
        end
    end
    if found > 1
        return nothing
    elseif found == 0
        throw(ArgumentError("$(found) ways are open, which way should I go?"))
    end
    for (inext, jnext) in paths
        if get_data(data, inext, jnext, m) == UInt8('.')
            return inext, jnext
        end
    end
    throw(ArgumentError("Unreachable"))
end


function read_data()::Tuple{Vector{UInt8},Int,Int}
    data = Vector{Vector{UInt8}}()
    open("2026/day9/input.txt", "r") do file
        for line in eachline(file)
            push!(data, collect(line))
        end
    end
    return reduce(vcat, data), length(data), length(data[1])
end


function main()
    data, n, m = read_data()

    solve!(data, n, m, 1)
    solve!(data, n, m, 2)

    @show calculate_total_price(data, n, m)
end

@time main()