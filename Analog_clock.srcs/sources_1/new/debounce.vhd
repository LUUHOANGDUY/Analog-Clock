library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity debounce is
    generic (
        DEB_MAX     : integer := 2000000;  -- 20 ms o 100 MHz
        HOLD_DELAY  : integer := 50000000; -- 0.5 s bat dau tua nhanh
        REPEAT_RATE : integer := 12000000  -- 0.12 s/lan khi giu nut
    );
    port (
        clk       : in  std_logic;
        btn_in    : in  std_logic;
        btn_state : out std_logic; -- Muc on dinh da loc nhieu
        btn_pulse : out std_logic  -- Xung 1 chu ky + tu dong lap
    );
end entity;

architecture rtl of debounce is
    signal sync_ff  : std_logic_vector(1 downto 0) := "00";
    signal deb_cnt  : integer range 0 to DEB_MAX := 0;
    signal deb_reg  : std_logic := '0';
    signal deb_prev : std_logic := '0';
    signal hold_cnt : integer range 0 to HOLD_DELAY := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- 2 tang Flip-Flop chong sieu on dinh (Metastability)
            sync_ff <= sync_ff(0) & btn_in;

            -- Loc nhieu phim trong khoang DEB_MAX
            if sync_ff(1) /= deb_reg then
                if deb_cnt = DEB_MAX then
                    deb_reg <= sync_ff(1);
                    deb_cnt <= 0;
                else
                    deb_cnt <= deb_cnt + 1;
                end if;
            else
                deb_cnt <= 0;
            end if;

            -- Tao xung don + Auto-repeat khi nhan giu
            deb_prev  <= deb_reg;
            btn_pulse <= '0';
            if deb_reg = '1' then
                if deb_prev = '0' then
                    btn_pulse <= '1';
                    hold_cnt  <= 0;
                elsif hold_cnt = HOLD_DELAY then
                    btn_pulse <= '1';
                    hold_cnt  <= HOLD_DELAY - REPEAT_RATE;
                else
                    hold_cnt <= hold_cnt + 1;
                end if;
            else
                hold_cnt <= 0;
            end if;
        end if;
    end process;

    btn_state <= deb_reg;
end architecture;
