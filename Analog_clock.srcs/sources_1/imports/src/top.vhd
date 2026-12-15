library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top is
    port (
        clk_100m : in  std_logic;
        btn_rst  : in  std_logic; -- BTN0: Reset gio ve 12:00:00
        btn_hour : in  std_logic; -- BTN1: Tang gio (giu de tua nhanh)
        btn_min  : in  std_logic; -- BTN2: Tang phut (giu de tua nhanh)

        VGA_HS_O : out std_logic;
        VGA_VS_O : out std_logic;
        VGA_R    : out std_logic_vector(3 downto 0);
        VGA_G    : out std_logic_vector(3 downto 0);
        VGA_B    : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of top is
    signal rst_clean      : std_logic;
    signal inc_hour_pulse : std_logic;
    signal inc_min_pulse  : std_logic;

    signal hh : integer range 0 to 23;
    signal mm : integer range 0 to 59;
    signal ss : integer range 0 to 59;

    signal h_count  : integer range 0 to 799;
    signal v_count  : integer range 0 to 524;
    signal hsync_w  : std_logic;
    signal vsync_w  : std_logic;
    signal vid_on_w : std_logic;
begin
    -- 1. Cac khoi chong doi phim
    u_deb_rst : entity work.debounce
        port map (
            clk       => clk_100m,
            btn_in    => btn_rst,
            btn_state => rst_clean,
            btn_pulse => open
        );

    u_deb_hour : entity work.debounce
        port map (
            clk       => clk_100m,
            btn_in    => btn_hour,
            btn_state => open,
            btn_pulse => inc_hour_pulse
        );

    u_deb_min : entity work.debounce
        port map (
            clk       => clk_100m,
            btn_in    => btn_min,
            btn_state => open,
            btn_pulse => inc_min_pulse
        );

    -- 2. Khoi dem thoi gian thuc
    u_time : entity work.time_counter
        generic map (CLK_HZ => 100000000)
        port map (
            clk      => clk_100m,
            rst      => rst_clean,
            inc_hour => inc_hour_pulse,
            inc_min  => inc_min_pulse,
            hours    => hh,
            mins     => mm,
            secs     => ss
        );

    -- 3. Khoi tao xung dong bo VGA 640x480 @ 60Hz
    u_vga : entity work.vga_sync
        port map (
            clk_100m => clk_100m,
            h_count  => h_count,
            v_count  => v_count,
            hsync    => hsync_w,
            vsync    => vsync_w,
            video_on => vid_on_w
        );

    -- 4. Khoi dung hinh luong giac Pipeline 6 tang
    u_render : entity work.clock_renderer
        port map (
            clk_100m => clk_100m,
            hours    => hh,
            mins     => mm,
            secs     => ss,
            h_count  => h_count,
            v_count  => v_count,
            hsync_in => hsync_w,
            vsync_in => vsync_w,
            vid_in   => vid_on_w,
            VGA_HS_O => VGA_HS_O,
            VGA_VS_O => VGA_VS_O,
            VGA_R    => VGA_R,
            VGA_G    => VGA_G,
            VGA_B    => VGA_B
        );
end architecture;
