library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity time_counter is
    generic (
        CLK_HZ : integer := 100000000
    );
    port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        inc_hour : in  std_logic;
        inc_min  : in  std_logic;
        hours    : out integer range 0 to 23;
        mins     : out integer range 0 to 59;
        secs     : out integer range 0 to 59
    );
end entity;

architecture rtl of time_counter is
    signal div_count : integer range 0 to CLK_HZ-1 := 0;
    signal h : integer range 0 to 23 := 12;
    signal m : integer range 0 to 59 := 0;
    signal s : integer range 0 to 59 := 0;
begin
    process(clk)
        variable tick_1s    : boolean;
        variable min_carry  : boolean;
        variable hour_carry : boolean;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                div_count <= 0;
                h <= 12;
                m <= 0;
                s <= 0;
            else
                tick_1s    := (div_count = CLK_HZ - 1);
                min_carry  := false;
                hour_carry := false;

                if tick_1s then
                    div_count <= 0;
                    if s = 59 then
                        s <= 0;
                        min_carry := true;
                    else
                        s <= s + 1;
                    end if;
                else
                    div_count <= div_count + 1;
                end if;

                if min_carry or (inc_min = '1') then
                    if m = 59 then
                        m <= 0;
                        if min_carry then
                            hour_carry := true;
                        end if;
                    else
                        m <= m + 1;
                    end if;
                end if;

                if hour_carry or (inc_hour = '1') then
                    if h = 23 then
                        h <= 0;
                    else
                        h <= h + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;

    hours <= h;
    mins  <= m;
    secs  <= s;
end architecture;
