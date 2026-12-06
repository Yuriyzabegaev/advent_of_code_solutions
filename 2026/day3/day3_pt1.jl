function locate_bottom_right_point(lines, itopright, jtopright, itopleft, jtopleft)
    square_count = 0
    for i in (itopright+1):length(lines)
        if lines[i][jtopright] == '#' && lines[i][jtopleft] == '#'
            if (i - itopleft) == (jtopright - jtopleft)
                square_count += 1
                # @show itopleft, jtopleft, i, jtopright
            end
        end
    end
    return square_count
end

function locate_top_right_point(lines, istart, jstart)
    square_count = 0
    for j in (jstart+1):length(lines[1])
        if lines[istart][j] == '#'
            square_count += locate_bottom_right_point(lines, istart, j, istart, jstart)
        end
    end
    return square_count
end

function main()
    lines = readlines("2026/day3/input.txt")

    count_squares = 0

    for i in eachindex(lines)
        for j in eachindex(lines[1])
            if lines[i][j] == '#'
                count_squares += locate_top_right_point(lines, i, j)
            end
        end
    end

    return count_squares
end

main()
