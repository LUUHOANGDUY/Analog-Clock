library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_top is
end tb_top;

architecture sim of tb_top is
    signal clk_100m : std_logic := '0';
    signal btn_rst  : std_logic := '0';
    signal btn_hour : std_logic := '0';
    signal btn_min  : std_logic := '0';
    signal VGA_HS_O : std_logic;
    signal VGA_VS_O : std_logic;
    signal VGA_R    : std_logic_vector(3 downto 0);
    signal VGA_G    : std_logic_vector(3 downto 0);
    signal VGA_B    : std_logic_vector(3 downto 0);

    constant CLK_PERIOD : time := 10 ns; -- Xung nh?p 100 MHz
begin
    -- G?i th?c th? ??nh top.vhd
    uut : entity work.top
        port map (
            clk_100m => clk_100m,
            btn_rst  => btn_rst,
            btn_hour => btn_hour,
            btn_min  => btn_min,
            VGA_HS_O => VGA_HS_O,
            VGA_VS_O => VGA_VS_O,
            VGA_R    => VGA_R,
            VGA_G    => VGA_G,
            VGA_B    => VGA_B
        );

    -- T?o xung clock 100 MHz
    clk_process : process
    begin
        clk_100m <= '0';
        wait for CLK_PERIOD / 2;
        clk_100m <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- K?ch b?n kích thích ??u vào (Reset -> Ch?nh gi? -> Ch?nh phút)
    stim_proc : process
    begin
        -- 1. C?p tín hi?u Reset ban ??u trong 100 ns
        btn_rst <= '1';
        wait for 100 ns;
        btn_rst <= '0';
        wait for 1 ms;

        -- 2. Gi? l?p nh?n nút ch?nh gi? (gi? 25 ms ?? v??t ng??ng ch?ng d?i 20 ms)
        btn_hour <= '1';
        wait for 25 ms;
        btn_hour <= '0';
        wait for 2 ms;

        -- 3. Gi? l?p nh?n nút ch?nh phút (gi? 25 ms)
        btn_min <= '1';
        wait for 25 ms;
        btn_min <= '0';
        wait for 2 ms;

        wait; -- D?ng kích thích, gi? tr?ng thái quan sát sóng VGA
    end process;
end sim;