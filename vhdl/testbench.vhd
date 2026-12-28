library ieee;
use ieee.std_logic_1164.all;

entity tb_music_player is
end entity tb_music_player;

architecture sim of tb_music_player is
    -- 20 ns (50 MHz) time-scaled simulation stand-in for the 2 Hz (500 ms) hardware clock
    constant CLK_PERIOD : time := 20 ns;

    signal clk        : std_logic := '0';
    signal rst_n      : std_logic := '0';
    signal melody_btn : std_logic := '0';
    signal leds_out   : std_logic_vector(3 downto 0);
    signal buzzer_out : std_logic_vector(3 downto 0);
    signal sim_done   : boolean := false;

    function slv4_to_str(v : std_logic_vector(3 downto 0)) return string is
        variable res : string(1 to 4);
    begin
        for i in 0 to 3 loop
            case v(3 - i) is
                when '0'    => res(i + 1) := '0';
                when '1'    => res(i + 1) := '1';
                when 'U'    => res(i + 1) := 'U';
                when 'X'    => res(i + 1) := 'X';
                when 'Z'    => res(i + 1) := 'Z';
                when others => res(i + 1) := '?';
            end case;
        end loop;
        return res;
    end function slv4_to_str;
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
        procedure check_next_cycle(
            constant expected  : in std_logic_vector(3 downto 0);
            constant label_msg : in string
        ) is
        begin
            wait until rising_edge(clk);
            wait for 1 ns;
            assert leds_out = expected
                report label_msg & ": expected leds_out=" & slv4_to_str(expected)
                       & " but got " & slv4_to_str(leds_out)
                severity failure;
            assert buzzer_out = leds_out
                report label_msg & ": buzzer_out=" & slv4_to_str(buzzer_out)
                       & " does not match leds_out=" & slv4_to_str(leds_out)
                severity failure;
        end procedure check_next_cycle;
    begin
        -- Phase 0: Initial state under active-low reset
        rst_n      <= '0';
        melody_btn <= '0';
        wait for 5 ns;
        assert leds_out = "0000"
            report "Initial power-up before first clock edge: expected leds_out=0000 but got "
                   & slv4_to_str(leds_out)
            severity failure;
        assert buzzer_out = leds_out
            report "Initial power-up: buzzer_out does not match leds_out"
            severity failure;

        -- Edge 1 (t = 10 ns): led_ff_bank has no async reset (74LS74D schematic), latching decoded cnt=00 -> 0001
        check_next_cycle("0001", "Reset active (edge 1)");

        -- Release reset cleanly between clock edges (t = 20 ns)
        wait for 9 ns;
        rst_n <= '1';

        -- Phase 1: Mode 1 (mode_sel = '0') full 4-step sequence + wraparound
        -- Note: led_ff_bank adds 1-cycle pipeline latency, sampling pre-edge cnt_q
        check_next_cycle("0001", "Mode 1 step 0 (cnt=00)");
        check_next_cycle("0010", "Mode 1 step 1 (cnt=01)");
        check_next_cycle("0100", "Mode 1 step 2 (cnt=10)");
        check_next_cycle("1000", "Mode 1 step 3 (cnt=11)");
        check_next_cycle("0001", "Mode 1 wraparound step 0 (cnt=00)");

        -- Phase 2: Toggle melody_btn (Mode 1 -> Mode 2, mode_sel = '1') mid-sequence (cnt_q = 01)
        wait for 4 ns;
        melody_btn <= '1';
        wait for 8 ns;
        melody_btn <= '0';

        check_next_cycle("0001", "Mode 2 after mid-sequence toggle (cnt=01)");
        check_next_cycle("1000", "Mode 2 step (cnt=10)");
        check_next_cycle("0100", "Mode 2 step (cnt=11)");
        check_next_cycle("0010", "Mode 2 step (cnt=00)");
        check_next_cycle("0001", "Mode 2 wraparound (cnt=01)");

        -- Phase 3: Reset recovery while in Mode 2 (mode_sel stays '1', cnt_q resets to 00)
        wait for 4 ns;
        rst_n <= '0';
        check_next_cycle("0010", "Reset active in Mode 2 (cnt=00 -> 0010)");

        wait for 9 ns;
        rst_n <= '1';
        check_next_cycle("0010", "Mode 2 post-reset step 0 (cnt=00)");
        check_next_cycle("0001", "Mode 2 post-reset step 1 (cnt=01)");
        check_next_cycle("1000", "Mode 2 post-reset step 2 (cnt=10)");
        check_next_cycle("0100", "Mode 2 post-reset step 3 (cnt=11)");

        -- Phase 4: Second melody_btn press (Mode 2 -> Mode 1, mode_sel = '0') at cnt_q = 00
        wait for 4 ns;
        melody_btn <= '1';
        wait for 8 ns;
        melody_btn <= '0';

        check_next_cycle("0001", "Mode 1 restored step 0 (cnt=00)");
        check_next_cycle("0010", "Mode 1 restored step 1 (cnt=01)");
        check_next_cycle("0100", "Mode 1 restored step 2 (cnt=10)");
        check_next_cycle("1000", "Mode 1 restored step 3 (cnt=11)");

        wait for 5 ns;
        report "ALL CHECKS PASSED: Mode 1, Mode 2, reset recovery, and Mode 2 -> Mode 1 toggle verified."
            severity note;
        sim_done <= true;
        wait;
    end process stim_proc;
end architecture sim;
