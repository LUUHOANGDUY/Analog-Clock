library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_sync is
    port (
        clk_100m : in  std_logic;
        h_count  : out integer range 0 to 799;
        v_count  : out integer range 0 to 524;
        hsync    : out std_logic;
        vsync    : out std_logic;
        video_on : out std_logic
    );
end entity;

architecture rtl of vga_sync is
    constant H_VISIBLE : integer := 640;
    constant H_FRONT   : integer := 16;
    constant H_SYNC    : integer := 96;
    constant H_TOTAL   : integer := 800;

    constant V_VISIBLE : integer := 480;
    constant V_FRONT   : integer := 10;
    constant V_SYNC    : integer := 2;
    constant V_TOTAL   : integer := 525;

    signal pix_div : unsigned(1 downto 0) := (others => '0');
    signal h_cnt   : integer range 0 to H_TOTAL-1 := 0;
    signal v_cnt   : integer range 0 to V_TOTAL-1 := 0;
begin
    -- Chia 100 MHz -> 25 MHz Pixel Clock Enable (chay tu do, khong bi ngat boi Reset gio)
    process(clk_100m)
    begin
        if rising_edge(clk_100m) then
            if pix_div = 3 then
                pix_div <= (others => '0');
                if h_cnt = H_TOTAL-1 then
                    h_cnt <= 0;
                    if v_cnt = V_TOTAL-1 then
                        v_cnt <= 0;
                    else
                        v_cnt <= v_cnt + 1;
                    end if;
                else
                    h_cnt <= h_cnt + 1;
                end if;
            else
                pix_div <= pix_div + 1;
            end if;
        end if;
    end process;

    h_count <= h_cnt;
    v_count <= v_cnt;

    hsync <= '0' when (h_cnt >= H_VISIBLE + H_FRONT and h_cnt < H_VISIBLE + H_FRONT + H_SYNC) else '1';
    vsync <= '0' when (v_cnt >= V_VISIBLE + V_FRONT and v_cnt < V_VISIBLE + V_FRONT + V_SYNC) else '1';
    video_on <= '1' when (h_cnt < H_VISIBLE and v_cnt < V_VISIBLE) else '0';
end architecture;
