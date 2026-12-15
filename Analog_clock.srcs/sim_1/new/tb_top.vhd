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

    constant CLK_PERIOD : time := 10 ns; -- Xung nhip 100 MHz
begin
    -- Goi thuc the dinh top.vhd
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

    -- Tao xung clock 100 MHz lien tuc
    clk_process : process
    begin
        clk_100m <= '0';
        wait for CLK_PERIOD / 2;
        clk_100m <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Kich ban mo phong tong the: Khoi tao (12:00:00) -> Chinh gio -> Chinh phut -> Reset
    stim_proc : process
    begin
        -- 1. Quan sat trang thai mac dinh ban dau (12:00:00) va quet VGA
        wait for 2 ms;

        -- 2. Gia lap nhan nut chinh gio BTN1 (> 20 ms de vuot loc chong doi)
        report "TB: Nhan btn_hour (tang gio 12 -> 13)";
        btn_hour <= '1';
        wait for 23 ms;
        btn_hour <= '0';
        wait for 2 ms;

        -- 3. Gia lap nhan nut chinh phut BTN2 (> 20 ms de vuot loc chong doi)
        report "TB: Nhan btn_min (tang phut 00 -> 01)";
        btn_min <= '1';
        wait for 23 ms;
        btn_min <= '0';
        wait for 2 ms;

        -- 4. Gia lap nhan nut Reset BTN0 (> 20 ms de dua dong ho ve lai 12:00:00)
        report "TB: Nhan btn_rst (reset ve 12:00:00)";
        btn_rst <= '1';
        wait for 23 ms;
        btn_rst <= '0';

        -- 5. Cho them 25 ms (hon 1 khung hinh VGA 16.8 ms) de nha chong doi va quan sat VGA_R/G/B
        wait for 25 ms;
        report "TB: Hoan thanh mo phong tong the 100 ms";
        wait;
    end process;
end sim;