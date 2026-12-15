library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

package trig_pkg is
    function sin_half(angle_half : integer) return integer;
    function cos_half(angle_half : integer) return integer;
    procedure check_ticks_sym(
        adx, ady      : in  integer;
        is_hour_tick  : out boolean;
        is_min_tick   : out boolean
    );
end package;

package body trig_pkg is
    type lut_t is array (0 to 359) of integer;
    constant SIN_LUT : lut_t := (
        0, 18, 36, 54, 71, 89, 107, 125, 143, 160, 178, 195,
        213, 230, 248, 265, 282, 299, 316, 333, 350, 367, 384, 400,
        416, 433, 449, 465, 481, 496, 512, 527, 543, 558, 573, 587,
        602, 616, 630, 644, 658, 672, 685, 698, 711, 724, 737, 749,
        761, 773, 784, 796, 807, 818, 828, 839, 849, 859, 868, 878,
        887, 896, 904, 912, 920, 928, 935, 943, 949, 956, 962, 968,
        974, 979, 984, 989, 994, 998, 1002, 1005, 1008, 1011, 1014, 1016,
        1018, 1020, 1022, 1023, 1023, 1024, 1024, 1024, 1023, 1023, 1022, 1020,
        1018, 1016, 1014, 1011, 1008, 1005, 1002, 998, 994, 989, 984, 979,
        974, 968, 962, 956, 949, 943, 935, 928, 920, 912, 904, 896,
        887, 878, 868, 859, 849, 839, 828, 818, 807, 796, 784, 773,
        761, 749, 737, 724, 711, 698, 685, 672, 658, 644, 630, 616,
        602, 587, 573, 558, 543, 527, 512, 496, 481, 465, 449, 433,
        416, 400, 384, 367, 350, 333, 316, 299, 282, 265, 248, 230,
        213, 195, 178, 160, 143, 125, 107, 89, 71, 54, 36, 18,
        0, -18, -36, -54, -71, -89, -107, -125, -143, -160, -178, -195,
        -213, -230, -248, -265, -282, -299, -316, -333, -350, -367, -384, -400,
        -416, -433, -449, -465, -481, -496, -512, -527, -543, -558, -573, -587,
        -602, -616, -630, -644, -658, -672, -685, -698, -711, -724, -737, -749,
        -761, -773, -784, -796, -807, -818, -828, -839, -849, -859, -868, -878,
        -887, -896, -904, -912, -920, -928, -935, -943, -949, -956, -962, -968,
        -974, -979, -984, -989, -994, -998, -1002, -1005, -1008, -1011, -1014, -1016,
        -1018, -1020, -1022, -1023, -1023, -1024, -1024, -1024, -1023, -1023, -1022, -1020,
        -1018, -1016, -1014, -1011, -1008, -1005, -1002, -998, -994, -989, -984, -979,
        -974, -968, -962, -956, -949, -943, -935, -928, -920, -912, -904, -896,
        -887, -878, -868, -859, -849, -839, -828, -818, -807, -796, -784, -773,
        -761, -749, -737, -724, -711, -698, -685, -672, -658, -644, -630, -616,
        -602, -587, -573, -558, -543, -527, -512, -496, -481, -465, -449, -433,
        -416, -400, -384, -367, -350, -333, -316, -299, -282, -265, -248, -230,
        -213, -195, -178, -160, -143, -125, -107, -89, -71, -54, -36, -18
    );

    function sin_half(angle_half : integer) return integer is
        variable a, d, result_v : integer;
    begin
        a := angle_half mod 720;
        if a < 0 then
            a := a + 720;
        end if;
        d := a / 2;
        if (a mod 2) = 0 then
            result_v := SIN_LUT(d);
        else
            result_v := (SIN_LUT(d) + SIN_LUT((d + 1) mod 360)) / 2;
        end if;
        return result_v;
    end function;

    function cos_half(angle_half : integer) return integer is
    begin
        return sin_half(angle_half + 180);
    end function;

    procedure check_ticks_sym(
        adx, ady      : in  integer;
        is_hour_tick  : out boolean;
        is_min_tick   : out boolean
    ) is
        variable sx, sy         : integer;
        variable dot_v, cross_v : integer;
    begin
        is_hour_tick := false;
        is_min_tick  := false;
        for i in 0 to 15 loop
            sx := sin_half(i * 12);
            sy := cos_half(i * 12);
            dot_v   := adx * sx + ady * sy;
            cross_v := adx * sy - ady * sx;

            if (i mod 5) = 0 then
                if (dot_v >= 162 * 1024) and (dot_v <= 181 * 1024) and (abs(cross_v) <= 2 * 1024) then
                    is_hour_tick := true;
                end if;
            else
                if (dot_v >= 172 * 1024) and (dot_v <= 181 * 1024) and (abs(cross_v) <= 1 * 1024) then
                    is_min_tick := true;
                end if;
            end if;
        end loop;
    end procedure;
end package body;