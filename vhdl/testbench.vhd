library ieee;
use ieee.std_logic_1164.all;

entity tb_music_player is
end entity tb_music_player;

architecture sim of tb_music_player is
    constant CLK_PERIOD : time := 20 ns;

    signal clk        : std_logic := '0';
    signal rst_n      : std_logic := '0';
    signal melody_btn : std_logic := '0';
    signal leds_out   : std_logic_vector(3 downto 0);
    signal buzzer_out : std_logic_vector(3 downto 0);
    signal sim_done   : boolean := false;
begin
    uut : entity work.music_player_top
        port map (
            clk        => clk,
            rst_n      => rst_n,
            melody_btn => melody_btn,
            leds_out   => leds_out,
            buzzer_out => buzzer_out
        );

    clk_gen : process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process clk_gen;

    stim_proc : process
    begin
        rst_n      <= '0';
        melody_btn <= '0';
        wait for 25 ns;

        rst_n <= '1';
        wait for 100 ns;

        melody_btn <= '1';
        wait for 10 ns;
        melody_btn <= '0';

        wait for 110 ns;

        rst_n <= '0';
        wait for 20 ns;
        rst_n <= '1';

        wait for 55 ns;

        sim_done <= true;
        wait;
    end process stim_proc;
end architecture sim;
