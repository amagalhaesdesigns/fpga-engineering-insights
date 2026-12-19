library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Educational four-beat Avalon-MM write host.
-- System reset is coordinated with the agent. operational_reset is a
-- synchronous one-cycle request, independent of system reset.
-- G_GRACEFUL_RESET=false intentionally abandons the burst for comparison.
entity avalon_mm_write_master is
    generic (
        G_GRACEFUL_RESET : boolean := true
    );
    port (
        clk               : in  std_logic;
        reset_n           : in  std_logic;
        start             : in  std_logic;
        operational_reset : in  std_logic;
        busy              : out std_logic;
        reset_applied     : out std_logic;
        av_address        : out std_logic_vector(15 downto 0);
        av_burstcount     : out std_logic_vector(2 downto 0);
        av_write          : out std_logic;
        av_writedata      : out std_logic_vector(31 downto 0);
        av_byteenable     : out std_logic_vector(3 downto 0);
        av_waitrequest    : in  std_logic
    );
end entity;

architecture rtl of avalon_mm_write_master is
    signal active        : std_logic := '0';
    signal reset_pending : std_logic := '0';
    signal beat          : natural range 0 to 3 := 0;
begin
    busy          <= active;
    av_address    <= x"0000";
    av_burstcount <= "100";
    av_byteenable <= "1111";
    av_write      <= active;
    av_writedata  <= std_logic_vector(to_unsigned(beat, 32));

    process(clk)
    begin
        if rising_edge(clk) then
            reset_applied <= '0';
            if reset_n = '0' then
                active        <= '0';
                reset_pending <= '0';
                beat          <= 0;
            elsif active = '0' then
                beat <= 0;
                if operational_reset = '1' then
                    reset_pending <= '0';
                    reset_applied <= '1';
                elsif start = '1' then
                    active <= '1';
                end if;
            elsif operational_reset = '1' and not G_GRACEFUL_RESET then
                -- INTENTIONALLY UNSAFE: leave the agent with an unfinished
                -- burst and potentially violate the stalled-command contract.
                active        <= '0';
                reset_pending <= '0';
                beat          <= 0;
                reset_applied <= '1';
            else
                if operational_reset = '1' then
                    reset_pending <= '1';
                end if;
                -- Advance only when the current write beat is accepted.
                if av_waitrequest = '0' then
                    if beat = 3 then
                        active <= '0';
                        beat   <= 0;
                        if reset_pending = '1' or operational_reset = '1' then
                            reset_pending <= '0';
                            reset_applied <= '1';
                        end if;
                    else
                        beat <= beat + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
end architecture;
