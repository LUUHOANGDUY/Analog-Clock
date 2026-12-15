library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.trig_pkg.ALL;
use work.font_pkg.ALL;

entity clock_renderer is
    port (
        clk_100m : in  std_logic;
        hours    : in  integer range 0 to 23;
        mins     : in  integer range 0 to 59;
        secs     : in  integer range 0 to 59;
        h_count  : in  integer range 0 to 799;
        v_count  : in  integer range 0 to 524;
        hsync_in : in  std_logic;
        vsync_in : in  std_logic;
        vid_in   : in  std_logic;

        VGA_HS_O : out std_logic;
        VGA_VS_O : out std_logic;
        VGA_R    : out std_logic_vector(3 downto 0);
        VGA_G    : out std_logic_vector(3 downto 0);
        VGA_B    : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of clock_renderer is
    subtype coord_t  is integer range -640 to 640;
    subtype ucoord_t is integer range 0 to 640;
    subtype trig_t   is integer range -1024 to 1024;
    subtype prod_t   is integer range -1000000 to 1000000;
    subtype idx_t    is integer range 0 to 359;

    type tick_prod_arr is array (0 to 15) of prod_t;
    type num_coord_arr is array (1 to 12) of coord_t;

    constant NUM_DX : num_coord_arr := (70, 121, 140, 121, 70, 0, -70, -121, -140, -121, -70, 0);
    constant NUM_DY : num_coord_arr := (121, 70, 0, -70, -121, -140, -121, -70, 0, 70, 121, 140);

    -- Khoi thanh ghi luong giac (4 nhip): Goc -> Chi so LUT -> Tra bang -> Noi suy tuyen tinh
    signal ang_h_reg, ang_m_reg, ang_s_reg : integer range 0 to 719 := 0;
    signal idx0_h, idx1_h, cidx0_h, cidx1_h : idx_t := 0;
    signal idx0_m, idx1_m, cidx0_m, cidx1_m : idx_t := 0;
    signal idx0_s, idx1_s, cidx0_s, cidx1_s : idx_t := 0;
    signal odd_h_d1, odd_m_d1, odd_s_d1     : std_logic := '0';
    signal odd_h_d2, odd_m_d2, odd_s_d2     : std_logic := '0';

    signal s0_h, s1_h, c0_h, c1_h : trig_t := 0;
    signal s0_m, s1_m, c0_m, c1_m : trig_t := 0;
    signal s0_s, s1_s, c0_s, c1_s : trig_t := 0;
    signal sx_h, sy_h : trig_t := 0;
    signal sx_m, sy_m : trig_t := 0;
    signal sx_s, sy_s : trig_t := 0;

    -- Thanh ghi Tang Pipeline 1: Chuyen doi toa do tam (dx, dy) va tinh binh phuong (dx^2, dy^2)
    signal dx_s1a, dy_s1a   : coord_t := 0;
    signal dx2_s1a, dy2_s1a : integer range 0 to 410000 := 0;
    signal hs_s1a, vs_s1a, vid_s1a : std_logic := '0';

    -- Thanh ghi Tang Pipeline 2: Tinh tri tuyet doi (|dx|, |dy|) va binh phuong ban kinh (r^2)
    signal dx_s1b, dy_s1b         : coord_t := 0;
    signal abs_dx_s1b, abs_dy_s1b : ucoord_t := 0;
    signal r2_s1b                 : integer range 0 to 820000 := 0;
    signal hs_s1b, vs_s1b, vid_s1b : std_logic := '0';

    -- Thanh ghi Tang Pipeline 3: Nhan toa do voi sin/cos bang DSP va giai ma vector 15-bit chu so
    signal h_dx_sx, h_dy_sy, h_dx_sy, h_dy_sx : prod_t := 0;
    signal m_dx_sx, m_dy_sy, m_dx_sy, m_dy_sx : prod_t := 0;
    signal s_dx_sx, s_dy_sy, s_dx_sy, s_dy_sx : prod_t := 0;
    signal t_adx_sx, t_ady_sy, t_adx_sy, t_ady_sx : tick_prod_arr := (others => 0);
    signal r2_s2a                 : integer range 0 to 820000 := 0;
    signal dial_num_vec_s2a       : std_logic_vector(14 downto 0) := (others => '0');
    signal hs_s2a, vs_s2a, vid_s2a : std_logic := '0';

    -- Thanh ghi Tang Pipeline 4: Tinh dot/cross product, so sanh nguong hinh hoc va gop OR chu so
    signal hit_face_s2b, hit_rim_s2b, hit_center_s2b : boolean := false;
    signal hit_h_s2b, hit_m_s2b, hit_s_s2b           : boolean := false;
    signal hit_dial_num_s2b                          : boolean := false;
    signal htick_vec_s2b, mtick_vec_s2b              : std_logic_vector(15 downto 0) := (others => '0');
    signal hs_s2b, vs_s2b, vid_s2b : std_logic := '0';

    -- Thanh ghi Tang Pipeline 5: Gop OR 16-bit vach chia gio/phut va dong bo hoa tin hieu hit
    signal hit_face_s2c, hit_rim_s2c, hit_center_s2c : boolean := false;
    signal hit_htick_s2c, hit_mtick_s2c              : boolean := false;
    signal hit_h_s2c, hit_m_s2c, hit_s_s2c           : boolean := false;
    signal hit_dial_num_s2c                          : boolean := false;
    signal hs_s2c, vs_s2c, vid_s2c : std_logic := '0';

    attribute keep : string;
    attribute keep of idx0_h, idx1_h, cidx0_h, cidx1_h : signal is "true";
    attribute keep of idx0_m, idx1_m, cidx0_m, cidx1_m : signal is "true";
    attribute keep of idx0_s, idx1_s, cidx0_s, cidx1_s : signal is "true";
    attribute keep of s0_h, s1_h, c0_h, c1_h : signal is "true";
    attribute keep of s0_m, s1_m, c0_m, c1_m : signal is "true";
    attribute keep of s0_s, s1_s, c0_s, c1_s : signal is "true";
    attribute keep of sx_h, sy_h, sx_m, sy_m, sx_s, sy_s : signal is "true";
    attribute keep of dial_num_vec_s2a, hit_dial_num_s2b : signal is "true";

    function eval_hand(
        p_dx_sx, p_dy_sy, p_dx_sy, p_dy_sx : prod_t;
        r_min, r_max, half_width           : integer
    ) return boolean is
        variable dot_v, cross_v : integer range -2000000 to 2000000;
    begin
        dot_v   := p_dx_sx + p_dy_sy;
        cross_v := p_dx_sy - p_dy_sx;
        return (dot_v >= r_min * 1024) and
               (dot_v <= r_max * 1024) and
               (abs(cross_v) <= half_width * 1024);
    end function;

    -- Tra ve vector 15-bit rieng le cho tung o chu so (khong gop OR trong cung 1 nhip)
    function eval_dial_vec(dx, dy : coord_t) return std_logic_vector is
        variable rx, ry : integer;
        variable vec_v  : std_logic_vector(14 downto 0) := (others => '0');
    begin
        for k in 1 to 9 loop
            rx := (dx - NUM_DX(k)) + 8;
            ry := (NUM_DY(k) - dy) + 8;
            if (rx >= 0) and (rx < 16) and (ry >= 0) and (ry < 16) then
                if get_font_pixel(k, rx / 2, ry / 2) then
                    vec_v(k - 1) := '1';
                end if;
            end if;
        end loop;

        for k in 10 to 12 loop
            rx := (dx - NUM_DX(k)) + 16;
            ry := (NUM_DY(k) - dy) + 8;
            if (ry >= 0) and (ry < 16) then
                if (rx >= 0) and (rx < 16) then
                    if get_font_pixel(1, rx / 2, ry / 2) then
                        vec_v(9 + (k - 10)*2) := '1';
                    end if;
                elsif (rx >= 16) and (rx < 32) then
                    if get_font_pixel(k - 10, (rx - 16) / 2, ry / 2) then
                        vec_v(10 + (k - 10)*2) := '1';
                    end if;
                end if;
            end if;
        end loop;
        return vec_v;
    end function;
begin
    -- Khoi tinh luong giac (4 nhip): Quy doi gio/phut/giay sang goc va noi suy gia tri sin/cos cho 3 kim
    process(clk_100m)
        variable d_s, d_m, d_h : idx_t;
    begin
        if rising_edge(clk_100m) then
            ang_s_reg <= secs * 12;
            ang_m_reg <= mins * 12 + secs / 5;
            ang_h_reg <= (hours mod 12) * 60 + mins;

            d_s := ang_s_reg / 2;
            idx0_s <= d_s;
            if d_s = 359 then idx1_s <= 0; else idx1_s <= d_s + 1; end if;
            if d_s >= 270 then cidx0_s <= d_s - 270; else cidx0_s <= d_s + 90; end if;
            if d_s >= 269 then cidx1_s <= d_s - 269; else cidx1_s <= d_s + 91; end if;
            if (ang_s_reg mod 2) = 1 then odd_s_d1 <= '1'; else odd_s_d1 <= '0'; end if;

            d_m := ang_m_reg / 2;
            idx0_m <= d_m;
            if d_m = 359 then idx1_m <= 0; else idx1_m <= d_m + 1; end if;
            if d_m >= 270 then cidx0_m <= d_m - 270; else cidx0_m <= d_m + 90; end if;
            if d_m >= 269 then cidx1_m <= d_m - 269; else cidx1_m <= d_m + 91; end if;
            if (ang_m_reg mod 2) = 1 then odd_m_d1 <= '1'; else odd_m_d1 <= '0'; end if;

            d_h := ang_h_reg / 2;
            idx0_h <= d_h;
            if d_h = 359 then idx1_h <= 0; else idx1_h <= d_h + 1; end if;
            if d_h >= 270 then cidx0_h <= d_h - 270; else cidx0_h <= d_h + 90; end if;
            if d_h >= 269 then cidx1_h <= d_h - 269; else cidx1_h <= d_h + 91; end if;
            if (ang_h_reg mod 2) = 1 then odd_h_d1 <= '1'; else odd_h_d1 <= '0'; end if;

            s0_s <= sin_half(idx0_s * 2); s1_s <= sin_half(idx1_s * 2);
            c0_s <= sin_half(cidx0_s * 2); c1_s <= sin_half(cidx1_s * 2);
            odd_s_d2 <= odd_s_d1;

            s0_m <= sin_half(idx0_m * 2); s1_m <= sin_half(idx1_m * 2);
            c0_m <= sin_half(cidx0_m * 2); c1_m <= sin_half(cidx1_m * 2);
            odd_m_d2 <= odd_m_d1;

            s0_h <= sin_half(idx0_h * 2); s1_h <= sin_half(idx1_h * 2);
            c0_h <= sin_half(cidx0_h * 2); c1_h <= sin_half(cidx1_h * 2);
            odd_h_d2 <= odd_h_d1;

            if odd_s_d2 = '1' then sx_s <= (s0_s + s1_s) / 2; sy_s <= (c0_s + c1_s) / 2;
            else sx_s <= s0_s; sy_s <= c0_s; end if;

            if odd_m_d2 = '1' then sx_m <= (s0_m + s1_m) / 2; sy_m <= (c0_m + c1_m) / 2;
            else sx_m <= s0_m; sy_m <= c0_m; end if;

            if odd_h_d2 = '1' then sx_h <= (s0_h + s1_h) / 2; sy_h <= (c0_h + c1_h) / 2;
            else sx_h <= s0_h; sy_h <= c0_h; end if;
        end if;
    end process;

    -- Tang Pipeline 1: Chuyen doi toa do pixel (h_count, v_count) sang he toa do tam (dx, dy) va tinh binh phuong (dx^2, dy^2)
    process(clk_100m)
        variable v_dx, v_dy : coord_t;
    begin
        if rising_edge(clk_100m) then
            v_dx := h_count - 320;
            v_dy := 240 - v_count;
            dx_s1a  <= v_dx; dy_s1a  <= v_dy;
            dx2_s1a <= v_dx * v_dx; dy2_s1a <= v_dy * v_dy;
            hs_s1a <= hsync_in; vs_s1a <= vsync_in; vid_s1a <= vid_in;
        end if;
    end process;

    -- Tang Pipeline 2: Tinh gia tri tuyet doi (|dx|, |dy|) cho doi xung goc phan tu va tinh binh phuong ban kinh (r^2)
    process(clk_100m)
    begin
        if rising_edge(clk_100m) then
            dx_s1b <= dx_s1a; dy_s1b <= dy_s1a;
            abs_dx_s1b <= abs(dx_s1a); abs_dy_s1b <= abs(dy_s1a);
            r2_s1b <= dx2_s1a + dy2_s1a;
            hs_s1b <= hs_s1a; vs_s1b <= vs_s1a; vid_s1b <= vid_s1a;
        end if;
    end process;

    -- Tang Pipeline 3: Nhan toa do voi sin/cos qua khoi DSP (cho 3 kim va 16 vach chia) va giai ma bitmap 15-bit chu so
    process(clk_100m)
    begin
        if rising_edge(clk_100m) then
            h_dx_sx <= dx_s1b * sx_h; h_dy_sy <= dy_s1b * sy_h;
            h_dx_sy <= dx_s1b * sy_h; h_dy_sx <= dy_s1b * sx_h;

            m_dx_sx <= dx_s1b * sx_m; m_dy_sy <= dy_s1b * sy_m;
            m_dx_sy <= dx_s1b * sy_m; m_dy_sx <= dy_s1b * sx_m;

            s_dx_sx <= dx_s1b * sx_s; s_dy_sy <= dy_s1b * sy_s;
            s_dx_sy <= dx_s1b * sy_s; s_dy_sx <= dy_s1b * sx_s;

            for i in 0 to 15 loop
                t_adx_sx(i) <= abs_dx_s1b * sin_half(i * 12);
                t_ady_sy(i) <= abs_dy_s1b * cos_half(i * 12);
                t_adx_sy(i) <= abs_dx_s1b * cos_half(i * 12);
                t_ady_sx(i) <= abs_dy_s1b * sin_half(i * 12);
            end loop;

            dial_num_vec_s2a <= eval_dial_vec(dx_s1b, dy_s1b);

            r2_s2a <= r2_s1b;
            hs_s2a <= hs_s1b; vs_s2a <= vs_s1b; vid_s2a <= vid_s1b;
        end if;
    end process;

    -- Tang Pipeline 4: Tinh dot/cross product, kiem tra nguong hinh hoc (mat, vien, tam, 3 kim, vach chia) va gop OR 15-bit chu so
    process(clk_100m)
        variable dot_t, cross_t : integer range -2000000 to 2000000;
    begin
        if rising_edge(clk_100m) then
            hit_face_s2b   <= (r2_s2a <= 185*185);
            hit_rim_s2b    <= (r2_s2a >= 187*187) and (r2_s2a <= 191*191);
            hit_center_s2b <= (r2_s2a <= 5*5);

            for i in 0 to 15 loop
                dot_t   := t_adx_sx(i) + t_ady_sy(i);
                cross_t := t_adx_sy(i) - t_ady_sx(i);
                htick_vec_s2b(i) <= '0';
                mtick_vec_s2b(i) <= '0';
                if (i mod 5) = 0 then
                    if (dot_t >= 162 * 1024) and (dot_t <= 181 * 1024) and (abs(cross_t) <= 2 * 1024) then
                        htick_vec_s2b(i) <= '1';
                    end if;
                else
                    if (dot_t >= 172 * 1024) and (dot_t <= 181 * 1024) and (abs(cross_t) <= 1 * 1024) then
                        mtick_vec_s2b(i) <= '1';
                    end if;
                end if;
            end loop;

            hit_h_s2b <= eval_hand(h_dx_sx, h_dy_sy, h_dx_sy, h_dy_sx, 0, 105, 3);
            hit_m_s2b <= eval_hand(m_dx_sx, m_dy_sy, m_dx_sy, m_dy_sx, 0, 145, 2);
            hit_s_s2b <= eval_hand(s_dx_sx, s_dy_sy, s_dx_sy, s_dy_sx, 0, 160, 1);

            hit_dial_num_s2b <= (dial_num_vec_s2a /= "000000000000000");

            hs_s2b <= hs_s2a; vs_s2b <= vs_s2a; vid_s2b <= vid_s2a;
        end if;
    end process;

    -- Tang Pipeline 5: Gop OR vector 16-bit vach chia gio/phut va dong bo hoa toan bo tin hieu trung (hit)
    process(clk_100m)
    begin
        if rising_edge(clk_100m) then
            hit_face_s2c   <= hit_face_s2b;
            hit_rim_s2c    <= hit_rim_s2b;
            hit_center_s2c <= hit_center_s2b;
            hit_h_s2c      <= hit_h_s2b;
            hit_m_s2c      <= hit_m_s2b;
            hit_s_s2c      <= hit_s_s2b;
            hit_dial_num_s2c <= hit_dial_num_s2b;

            hit_htick_s2c <= (htick_vec_s2b /= "0000000000000000");
            hit_mtick_s2c <= (mtick_vec_s2b /= "0000000000000000");

            hs_s2c <= hs_s2b; vs_s2c <= vs_s2b; vid_s2c <= vid_s2b;
        end if;
    end process;

    -- Tang Pipeline 6: Tron mau theo thu tu uu tien cac lop do hoa va xuat tin hieu ra cong VGA
    process(clk_100m)
    begin
        if rising_edge(clk_100m) then
            if vid_s2c = '1' then
                VGA_R <= "0001"; VGA_G <= "0010"; VGA_B <= "0100";

                if hit_face_s2c then
                    VGA_R <= "0001"; VGA_G <= "0001"; VGA_B <= "0010";
                end if;
                if hit_rim_s2c then
                    VGA_R <= "1111"; VGA_G <= "1010"; VGA_B <= "0010";
                end if;
                if hit_mtick_s2c then
                    VGA_R <= "0111"; VGA_G <= "1000"; VGA_B <= "1001";
                end if;
                if hit_htick_s2c then
                    VGA_R <= "1111"; VGA_G <= "1100"; VGA_B <= "0100";
                end if;
                if hit_dial_num_s2c then
                    VGA_R <= "1111"; VGA_G <= "1101"; VGA_B <= "0111";
                end if;
                if hit_h_s2c then
                    VGA_R <= "1111"; VGA_G <= "1111"; VGA_B <= "1111";
                end if;
                if hit_m_s2c then
                    VGA_R <= "0010"; VGA_G <= "1111"; VGA_B <= "1111";
                end if;
                if hit_s_s2c then
                    VGA_R <= "1111"; VGA_G <= "0010"; VGA_B <= "0010";
                end if;
                if hit_center_s2c then
                    VGA_R <= "1111"; VGA_G <= "1111"; VGA_B <= "0000";
                end if;
            else
                VGA_R <= "0000"; VGA_G <= "0000"; VGA_B <= "0000";
            end if;

            VGA_HS_O <= hs_s2c;
            VGA_VS_O <= vs_s2c;
        end if;
    end process;
end architecture;