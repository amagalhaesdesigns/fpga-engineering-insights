library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_avalon_mm_write_master is
end entity;

architecture sim of tb_avalon_mm_write_master is
    signal clk, start, op_reset, stall : std_logic := '0';
    signal reset_n : std_logic := '0';
    signal safe_busy, unsafe_busy, safe_applied, unsafe_applied : std_logic;
    signal safe_write, unsafe_write : std_logic;
    signal safe_address, unsafe_address : std_logic_vector(15 downto 0);
    signal safe_count, unsafe_count : std_logic_vector(2 downto 0);
    signal safe_data, unsafe_data : std_logic_vector(31 downto 0);
    signal safe_be, unsafe_be : std_logic_vector(3 downto 0);
    signal safe_accepted, unsafe_accepted : natural := 0;
    signal finished : boolean := false;
begin
    clk <= not clk after 10 ns when not finished else '0';

    safe_host : entity work.avalon_mm_write_master
        generic map (G_GRACEFUL_RESET => true)
        port map (
            clk => clk, reset_n => reset_n, start => start,
            operational_reset => op_reset, busy => safe_busy,
            reset_applied => safe_applied, av_address => safe_address,
            av_burstcount => safe_count, av_write => safe_write,
            av_writedata => safe_data, av_byteenable => safe_be,
            av_waitrequest => stall
        );

    unsafe_host : entity work.avalon_mm_write_master
        generic map (G_GRACEFUL_RESET => false)
        port map (
            clk => clk, reset_n => reset_n, start => start,
            operational_reset => op_reset, busy => unsafe_busy,
            reset_applied => unsafe_applied, av_address => unsafe_address,
            av_burstcount => unsafe_count, av_write => unsafe_write,
            av_writedata => unsafe_data, av_byteenable => unsafe_be,
            av_waitrequest => stall
        );

    -- Minimal behavioral acceptance scoreboard, not a DDR3 timing model.
    process(clk)
        variable safe_was_stalled : boolean := false;
        variable previous_data : std_logic_vector(31 downto 0);
    begin
        if rising_edge(clk) then
            if reset_n = '0' then
                safe_accepted <= 0;
                unsafe_accepted <= 0;
                safe_was_stalled := false;
            else
                if safe_was_stalled then
                    assert safe_write = '1' and safe_data = previous_data
                        and safe_address = x"0000" and safe_count = "100"
                        and safe_be = "1111"
                        report "Safe host changed a stalled write beat"
                        severity failure;
                end if;
                safe_was_stalled := safe_write = '1' and stall = '1';
                previous_data := safe_data;
                if safe_write = '1' and stall = '0' then
                    assert safe_data = std_logic_vector(to_unsigned(safe_accepted mod 4, 32))
                        and safe_address = x"0000" and safe_count = "100"
                        and safe_be = "1111"
                        report "Safe write sequence mismatch" severity failure;
                    safe_accepted <= safe_accepted + 1;
                end if;
                if unsafe_write = '1' and stall = '0' then
                    assert unsafe_data = std_logic_vector(to_unsigned(unsafe_accepted mod 4, 32))
                        report "Unsafe host data sequence mismatch" severity failure;
                    unsafe_accepted <= unsafe_accepted + 1;
                end if;
            end if;
        end if;
    end process;

    stimulus : process
    begin
        wait until falling_edge(clk);
        reset_n <= '1';
        start <= '1';
        wait until falling_edge(clk);
        start <= '0';
        -- Baseline burst with backpressure.
        wait until safe_accepted = 2;
        wait until falling_edge(clk);
        stall <= '1';
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        stall <= '0';
        wait until safe_accepted = 4;
        wait until falling_edge(clk);
        assert unsafe_accepted = 4 and safe_busy = '0' and unsafe_busy = '0'
            report "Baseline burst did not complete" severity failure;
        report "PASS: normal burst with backpressure" severity note;

        -- Second burst: issue reset while the third beat is stalled.
        start <= '1';
        wait until falling_edge(clk);
        start <= '0';
        wait until safe_accepted = 6;
        wait until falling_edge(clk);
        stall <= '1';
        op_reset <= '1';
        wait until falling_edge(clk);
        assert unsafe_applied = '1' and unsafe_write = '0'
            report "Unsafe scenario did not interrupt the burst" severity failure;
        assert safe_applied = '0' and safe_write = '1' and safe_data = x"00000002"
            report "Safe host did not preserve its pending transfer" severity failure;
        op_reset <= '0';
        wait until falling_edge(clk);
        stall <= '0';
        -- Observe the safe reset pulse after the remaining beats are accepted.
        wait until safe_applied = '1';
        wait until falling_edge(clk);
        assert safe_accepted = 8 and unsafe_accepted = 6
            and safe_busy = '0' and unsafe_busy = '0'
            report "Expected 4 safe beats and 2 unsafe beats in second burst"
            severity failure;
        report "PASS: safe reset drained the burst; unsafe reset left two beats outstanding"
            severity note;
        finished <= true;
        std.env.stop;
        wait;
    end process;

    watchdog : process
    begin
        wait for 2 us;
        assert finished report "Testbench timeout" severity failure;
        wait;
    end process;
end architecture;
