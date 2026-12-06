using LinearAlgebra
using StaticArrays

function norm(p1::SVector{2,Int})
    return sqrt(p1[1] ^ 2 + p1[2]^2)
end

function cos(p1::SVector{2,Int}, p2::SVector{2,Int})
    return dot(p1, p2) / (norm(p1) * norm(p2))
end

function is_90_deg(p1, p2, p3)
    return cos(p3 - p2, p2 - p1) == 0
end

function is_p4_present(tree_set, seen_squares::Set{NTuple{4,SVector{2,Int}}}, p1, p2, p3)
    # assumes p1-p2-p3 give 90 deg.
    a = p3 - p2
    p4 = p1 + a
    if p4 in tree_set
        square = [p1, p2, p3, p4]
        sort!(square)
        square = NTuple{4,SVector{2,Int}}(square)
        if square ∉ seen_squares
            push!(seen_squares, square)
            # @show (p1, p2, p3, p4)
            return true
        end
    end
    return false
end

function sort_trees!(trees)
    sort!(trees, lt=(a, b) -> begin
        cosa = cos(a - [1, 1], SVector(1, 0))
        cosb = cos(b - [1, 1], SVector(1, 0))
        if cosa == cosb
            return a[2] < b[2]
        end
        return cosa > cosb
    end)
end


function main()
    trees = SVector{2,Int}[]
    trees_set = Set{SVector{2,Int}}()
    seen_squares = Set{NTuple{4,SVector{2,Int}}}()

    open("2026/day3/input.txt", "r") do file
        for (i, line) in enumerate(eachline(file))
            for (j, c) in enumerate(line)
                if c == '#'
                    push!(trees, [j, i])
                    push!(trees_set, [j, i])
                end
            end
        end
    end

    sort_trees!(trees)

    num_squares = 0

    for (i_p1, p1) in enumerate(trees)
        for i_p2 in (i_p1+1):length(trees)
            p2 = trees[i_p2]
            dst_p1_p2 = norm(p2 - p1)
            for i_p3 in (i_p2+1):length(trees)
                p3 = trees[i_p3]
                if norm(p3 - p2) == dst_p1_p2 && is_90_deg(p1, p2, p3) && is_p4_present(trees, seen_squares, p1, p2, p3)
                    num_squares += 1
                end
            end
        end
    end

    return num_squares
end

main()