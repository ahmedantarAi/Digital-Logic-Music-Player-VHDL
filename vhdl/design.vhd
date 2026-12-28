library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_4bit is
    port (
        clk   : in  std_logic;
        clr_n : in  std_logic;
        q     : out std_logic_vector(3 downto 0)
    );
end entity counter_4bit;

architecture behavioral of counter_4bit is
    signal cnt_reg : unsigned(3 downto 0) := (others => '0');
begin
    process (clk, clr_n)
    begin
        if clr_n = '0' then
            cnt_reg <= (others => '0');
        elsif rising_edge(clk) then
            cnt_reg <= cnt_reg + 1;
        end if;
    end process;

    q <= std_logic_vector(cnt_reg);
end architecture behavioral;

library ieee;
use ieee.std_logic_1164.all;

entity melody_toggle_ff is
    port (
        btn_clk : in  std_logic;
        mode_q  : out std_logic
    );
end entity melody_toggle_ff;

architecture behavioral of melody_toggle_ff is
    signal q_reg : std_logic := '0';
begin
    process (btn_clk)
    begin
        if rising_edge(btn_clk) then
            q_reg <= not q_reg;
        end if;
    end process;

    mode_q <= q_reg;
end architecture behavioral;

library ieee;
use ieee.std_logic_1164.all;

entity melody_xor is
    port (
        a : in  std_logic;
        b : in  std_logic;
        y : out std_logic
    );
end entity melody_xor;

architecture behavioral of melody_xor is
begin
    y <= a xor b;
end architecture behavioral;

library ieee;
use ieee.std_logic_1164.all;

entity decoder_2to4_al is
    port (
        g_n   : in  std_logic;
        sel_a : in  std_logic;
        sel_b : in  std_logic;
        y_n   : out std_logic_vector(3 downto 0)
    );
end entity decoder_2to4_al;

architecture behavioral of decoder_2to4_al is
begin
    process (g_n, sel_a, sel_b)
        variable sel : std_logic_vector(1 downto 0);
    begin
        if g_n = '1' then
            y_n <= "1111";
        else
            sel := sel_b & sel_a;
            case sel is
                when "00"   => y_n <= "1110";
                when "01"   => y_n <= "1101";
                when "10"   => y_n <= "1011";
                when "11"   => y_n <= "0111";
                when others => y_n <= "1111";
            end case;
        end if;
    end process;
end architecture behavioral;

library ieee;
use ieee.std_logic_1164.all;

entity led_ff_bank is
    port (
        clk : in  std_logic;
        d_n : in  std_logic_vector(3 downto 0);
        q_n : out std_logic_vector(3 downto 0)
    );
end entity led_ff_bank;

architecture behavioral of led_ff_bank is
    signal q_reg : std_logic_vector(3 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            q_reg <= not d_n;
        end if;
    end process;

    q_n <= q_reg;
end architecture behavioral;

library ieee;
use ieee.std_logic_1164.all;

entity music_player_top is
    port (
        clk        : in  std_logic;
        rst_n      : in  std_logic;
        melody_btn : in  std_logic;
        leds_out   : out std_logic_vector(3 downto 0);
        buzzer_out : out std_logic_vector(3 downto 0)
    );
end entity music_player_top;

architecture structural of music_player_top is
    -- Upper bits cnt_q(3 downto 2) are intentionally unused, matching unconnected 74LS161D pins QC/QD
    signal cnt_q      : std_logic_vector(3 downto 0);
    signal mode_sel   : std_logic;
    signal dec_sel_a  : std_logic;
    signal dec_out_n  : std_logic_vector(3 downto 0);
    signal out_bus    : std_logic_vector(3 downto 0);
begin
    u_cnt : entity work.counter_4bit
        port map (
            clk   => clk,
            clr_n => rst_n,
            q     => cnt_q
        );

    u1a_toggle : entity work.melody_toggle_ff
        port map (
            btn_clk => melody_btn,
            mode_q  => mode_sel
        );

    u_xora : entity work.melody_xor
        port map (
            a => cnt_q(0),
            b => mode_sel,
            y => dec_sel_a
        );

    u_deca : entity work.decoder_2to4_al
        port map (
            g_n   => '0',
            sel_a => dec_sel_a,
            sel_b => cnt_q(1),
            y_n   => dec_out_n
        );

    u_out_bank : entity work.led_ff_bank
        port map (
            clk => clk,
            d_n => dec_out_n,
            q_n => out_bus
        );

    leds_out   <= out_bus;
    buzzer_out <= out_bus;
end architecture structural;
