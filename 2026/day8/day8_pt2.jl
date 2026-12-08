function length_after_step(seed_length, step)
    res = seed_length + sum(0:(step))
    if res < 0
        throw(InputError("overflow"))
    end
    return res
end

function slow_pointer_range(step)
    return step:(step*2-1)
end

function fast_pointer_range(seed_length, step)
    tmp = length_after_step(seed_length, step)
    return (tmp-step+1):tmp
end

function steps_before_length(seed_length, start)
    for i in 1:100_000_000
        if start - length_after_step(seed_length, i) <= 0
            return i
        end
    end
    throw(ArgumentError("Too long"))
end

function main()
    lines = readlines("2026/day8/input.txt")
    str = collect(lines[1][7:end])
    @show String(str)
    @show start = parse(Int, lines[2][17:end]) + 100_000_000_000_000
    @show len = parse(Int, lines[3][18:end])

    seed_length = length(str)
    @show steps_before_pwd_start = steps_before_length(seed_length, start)
    @show steps_before_pwd_end = steps_before_length(seed_length, start + len)
    @show slow_pointer_end = slow_pointer_range(steps_before_pwd_end).stop
    @show steps_before_done_writing = steps_before_length(seed_length, slow_pointer_end)
    println()

    i = 0
    while i <= steps_before_done_writing
        for j in reverse(range(0, i - 1))
            push!(str, str[i+j])
        end
        i += 1
    end

    password_part = Vector{Char}()
    @show offset = fast_pointer_range(seed_length, steps_before_pwd_start).start
    for i in steps_before_pwd_start:steps_before_pwd_end
        slow_range = slow_pointer_range(i)
        @show i, slow_range
        for j in reverse(slow_range)
            push!(password_part, str[j])
        end
    end

    @show String(password_part[(start-offset+1):(start+len-offset)])
end

main()