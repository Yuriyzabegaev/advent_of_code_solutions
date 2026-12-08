function main()
    lines = readlines("2026/day8/input.txt")
    @show str = collect(lines[1][7:end])
    @show start = parse(Int, lines[2][17:end])
    @show len = parse(Int, lines[3][18:end])

    sizehint!(str, start + len)
    iterate = 1
    while length(str) < start + len
        for i in reverse(range(0, iterate - 1))
            push!(str, str[iterate+i])
        end
        iterate += 1
        @show String(str)
    end

    @show String(str[start:(start+len-1)])
end

main()