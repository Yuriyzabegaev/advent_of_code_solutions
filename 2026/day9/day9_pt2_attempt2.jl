using StaticArrays
# using Profile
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

function fill_no_guess!(data::Vector{UInt8}, n::Int, m::Int)
    clean = false
    num_updates = 0
    while !clean
        clean = true
        count_dirty = 0
        count_clean = 0
        for i in 1:n, j in 1:m
            options = find_possible_options(data, i, j, n, m)
            if sum(options) == 1
                count_dirty += 1
                for (index, option) in enumerate(options)
                    if option
                        set_data!(data, i, j, m, letter_from_index(index))
                        break
                    end
                end
                clean = false
                num_updates += 1
            else
                count_clean += 1
            end
        end
        # @show count_clean, count_backtrack
        # print_data(data)
    end
    return num_updates
end

function next_node(data::Vector{UInt8}, i_prev::Int, j_prev::Int, i::Int, j::Int, max_path::Int, m::Int)::Tuple{Int,Int,Int,Int,Int,Bool}
    istart = i
    jstart = j
    for path in 0:max_path
        current = get_data(data, i, j, m)
        if current == UInt8('.')
            return i, j, i_prev, j_prev, path, false
        end
        if (i == 1 && j == 1 && j_prev != 0) || (path > 0 && istart == i && jstart == j)
            return -1, -1, -1, -1, path, true
        end
        # while get_data(data, i, j) != UInt8('.')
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
    throw(ArgumentError("too long"))
end

function letter_from_index(index)
    return (UInt8('|'), UInt8('-'), UInt8('F'), UInt8('7'), UInt8('L'), UInt8('J'))[index]
end

function fill_backtrack(data_original, n, m, i, j, i_prev, j_prev, path_size, max_path_size)
    i_next, j_next, inext_m1, jnext_m1, path, is_loop = next_node(data_original, i_prev, j_prev, i, j, max_path_size, m)
    if is_loop
        # println("it is a loop, $(path_size+path), $(max_path_size)")
        return data_original, (path_size + path) == max_path_size
    end
    # println("($i, $j)->($i_next, $j_next), $(path_size+path)")
    options = find_possible_options(data_original, i_next, j_next, n, m)
    for (index, option) in enumerate(options)
        if !option
            continue
        end
        data = deepcopy(data_original)
        set_data!(data, i_next, j_next, m, letter_from_index(index))
        fill_no_guess!(data, n, m)  # We override data!!!
        # print_data(data)
        result, success = fill_backtrack(data, n, m, i_next, j_next, inext_m1, jnext_m1, path_size + path, max_path_size)
        if success
            return result, success
        end
    end
    # set_data(data_original, i_next, j_next, m, UInt8('.'))
    return data_original, false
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

    fill_no_guess!(data, n, m)

    path_size = n * m - sum(x -> x == UInt8('#'), data)
    print_data(data, n, m)

    # data, success = @time fill_backtrack(data, n, m, 1, 1, 1, 0, 0, path_size)

    # data, success = @profile fill_backtrack(data, n, m, 1, 1, 1, 0, 0, path_size)

    # Profile.print(format=:flat, sortedby=:count, C=false)

    # if !success
    #     throw(ArgumentError("not success"))
    # end

    # # count price
    # @show calculate_total_price(data, n, m)
end

main()
# @profile main()
# Profile.print(format=:flat, sortedby=:count, C=false)

# 6 stones, 24 total, 18 good