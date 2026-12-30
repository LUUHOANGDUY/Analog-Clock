library IEEE;
use IEEE.STD_LOGIC_1164.ALL;


entity tb_vga_sync is
end tb_vga_sync;

architecture sim of tb_vga_sync is
    signal clk_100m : std_logic := '0';
    signal h_count  : integer := 0;
    signal v_count  : integer := 0;
    signal hsync    : std_logic;
    signal vsync    : std_logic;
    signal video_on : std_logic;

    constant CLK_PERIOD : time := 10 ns; 
begin
    uut : entity work.vga_sync
        port map (
            clk_100m => clk_100m,
            h_count  => h_count,
            v_count  => v_count,
            hsync    => hsync,
            vsync    => vsync,
            video_on => video_on
        );

    clk_process : process
    begin
        clk_100m <= '0';
        wait for CLK_PERIOD / 2;
        clk_100m <= '1';
        wait for CLK_PERIOD / 2;
    end process;
end sim;
