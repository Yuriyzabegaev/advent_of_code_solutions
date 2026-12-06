function find_reachable_nodes(adjacency::Dict{Int,Vector{Int}}; steps_budget::Int, start::Int)::Set{Int}
    visited_nodes = Set{Int}()
    queue_budgets = [(start, steps_budget)]  # Julia has no queue in stdlib
    reachable_nodes = Set{Int}()
    while length(queue_budgets) > 0
        current_id, current_budget = popfirst!(queue_budgets)

        for neighbor_id in adjacency[current_id]
            if neighbor_id in visited_nodes
                continue
            end
            if current_budget >= 1
                push!(visited_nodes, neighbor_id)
                push!(queue_budgets, (neighbor_id, current_budget - 1))
            end
            if current_budget == 1
                push!(reachable_nodes, neighbor_id)
            end
        end
    end
    return reachable_nodes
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

    edge_ids = Int[]
    for (node_id, connections) in adjacency_map
        if length(connections) == 2
            push!(edge_ids, node_id)
        end
    end
    @assert length(edge_ids) == 4

    steps_limit = Int(div(sqrt(length(adjacency_map)), 2))
    @show length(adjacency_map), steps_limit

    reachable_nodes_from_edges = [find_reachable_nodes(adjacency_map, steps_budget=steps_limit, start=edge_id) for edge_id in edge_ids]

    median_nodes = Int[]
    for i in 1:length(edge_ids), j in (i+1):length(edge_ids)
        intersection = intersect(reachable_nodes_from_edges[i], reachable_nodes_from_edges[j])
        @show length(intersection)
        if length(intersection) == 1
            push!(median_nodes, first(intersection))
        end
    end
    @show median_nodes
    @assert length(median_nodes) == 4

    reachable_nodes_from_medians = [find_reachable_nodes(adjacency_map, steps_budget=steps_limit, start=edge_id) for edge_id in median_nodes]
    center = intersect(reachable_nodes_from_medians...)
    @show first(center)
    @assert length(center) == 1
end

main()