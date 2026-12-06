using LinearAlgebra

function find_distance_l1(adjacency::Dict{Int,Vector{Int}}; start_node::Int, end_node::Int)::Int
    visited_nodes = Set{Int}(start_node)
    queue_distance = [(start_node, 0)]  # Julia has no queue in stdlib
    while length(queue_distance) > 0
        current_id, current_distance = popfirst!(queue_distance)
        if current_id == end_node
            return current_distance
        end

        for neighbor_id in adjacency[current_id]
            if neighbor_id in visited_nodes
                continue
            end
            push!(visited_nodes, neighbor_id)
            push!(queue_distance, (neighbor_id, current_distance + 1))
        end
    end
    @assert false
end

function find_distance_linf(adjacency::Dict{Int,Vector{Int}}; start_node::Int, end_node::Int)::Int
    visited_nodes = Dict{Int,Int}(start_node => 0)
    queue = [start_node]  # Julia has no queue in stdlib
    while length(queue) > 0
        current_id = popfirst!(queue)


        for neighbor_id in adjacency[current_id]
            if haskey(visited_nodes, neighbor_id)
                continue
            end
            # push!(visited_nodes, neighbor_id)
            max_distance = 0
            seen_neighbors = 0
            for n2_id in adjacency[neighbor_id]
                if haskey(visited_nodes, n2_id)
                    seen_neighbors += 1
                    max_distance = max(max_distance, visited_nodes[n2_id])
                end
            end
            push!(queue, neighbor_id)
            if seen_neighbors == 1
                new_dist = max_distance + 1
            else
                new_dist = max_distance
            end
            @show start_node, neighbor_id, new_dist

            if neighbor_id == end_node
                return new_dist
            end

            visited_nodes[neighbor_id] = new_dist
        end
    end
    @assert false
end

function main()
    adjacency_map = Dict{Int,Vector{Int}}()

    open("2026/day6/input.txt", "r") do file
        for line in eachline(file)
            matches = match(r"(\d+)-(\d+)(?:,(\d+))?(?:,(\d+))?(?:,(\d+))?", line)
            node_id = parse(Int, matches.captures[1])
            row = get!(adjacency_map, node_id, Vector{Int}())
            for connection in matches.captures[2:end]
                if connection === nothing
                    continue
                end
                connection_id = parse(Int, connection)
                push!(row, connection_id)

                adjoint_vector = get!(adjacency_map, connection_id, Vector{Int}())
                push!(adjoint_vector, node_id)
            end
        end
    end

    @show d1 = find_distance_l1(adjacency_map, start_node=1, end_node=2026)
    @show d2 = find_distance_l1(adjacency_map, start_node=2, end_node=2026)
    @show d3 = find_distance_l1(adjacency_map, start_node=3, end_node=2026)
    @show d1_inf = find_distance_linf(adjacency_map, start_node=1, end_node=2026)
    @show d2_inf = find_distance_linf(adjacency_map, start_node=2, end_node=2026)
    @show d3_inf = find_distance_linf(adjacency_map, start_node=3, end_node=2026)

    for y in range(1, 100), x in range(1, 100)
        residual1 = abs(x - 47) + abs(y - 30) - d1
        residual2 = abs(x - 29) + abs(y - 59) - d2
        residual3 = abs(x - 56) + abs(y - 35) - d3
        residual1_inf = max(abs(x - 47), abs(y - 30)) - d1_inf
        residual2_inf = max(abs(x - 29), abs(y - 59)) - d2_inf
        residual3_inf = max(abs(x - 56), abs(y - 35)) - d3_inf
        if residual1 == residual2 == residual3 == residual1_inf == residual2_inf == residual3_inf == 0
            @show (x, y)
        end
    end

    # @show d1 = find_distance_l1(adjacency_map, start_node=1, end_node=7)
    # @show d2 = find_distance_l1(adjacency_map, start_node=2, end_node=7)
    # @show d3 = find_distance_l1(adjacency_map, start_node=3, end_node=7)
    # @show d1_inf = find_distance_linf(adjacency_map, start_node=1, end_node=7)
    # @show d2_inf = find_distance_linf(adjacency_map, start_node=2, end_node=7)
    # @show d3_inf = find_distance_linf(adjacency_map, start_node=3, end_node=7)

    # for y in range(1, 100), x in range(1, 100)
    #     residual1 = abs(x - 11) + abs(y - 20) - d1
    #     residual2 = abs(x - 10) + abs(y - 22) - d2
    #     residual3 = abs(x - 12) + abs(y - 20) - d3
    #     residual1_inf = max(x - 11, y - 20) - d1_inf
    #     residual2_inf = max(x - 10, y - 22) - d2_inf
    #     residual3_inf = max(x - 12, y - 20) - d3_inf
    #     if residual1 == residual2 == residual3 == residual1_inf == residual2_inf == residual3_inf == 0
    #         @show (x, y)
    #     end
    # end
end

main()