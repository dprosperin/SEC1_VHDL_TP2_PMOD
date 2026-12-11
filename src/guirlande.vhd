----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.11.2025 15:53:44
-- Design Name: 
-- Module Name: guirlande - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity guirlande is
    Port ( JB : out STD_LOGIC_VECTOR (7 downto 0); -- 8 leds par niveau
           clk: in  std_logic;
           signalA : in STD_LOGIC;
           led     : out STD_LOGIC_VECTOR (5 downto 0);
           signalB : in STD_LOGIC);
end guirlande;

architecture Behavioral of guirlande is
    signal compteur : integer range 0 to 29 := 0; -- sur 5 bits car on compte de 0 à 29
    
    signal consigne : unsigned(5 downto 0) := (others => '0'); -- sur 6 bits
    
    -- synchronisation A/B
    signal A_sync_0, A_sync_1 : std_logic := '0';
    signal B_sync_0, B_sync_1 : std_logic := '0';

    signal A_prev : std_logic := '0';
    
    signal divFreqCompare : unsigned(23 downto 0) := (others => '0'); 
begin
    process(clk)
        variable divFreq: unsigned(23 downto 0) := (others => '0'); -- sur 24 bits
    begin
       if rising_edge(clk) then
            if divFreq = divFreqCompare then
                divFreq := (others => '0');
                if compteur = 29 then
                    compteur <= 0;
                else 
                    compteur <= compteur + 1;
                end if;
            end if;
            divFreq := divFreq + 1;
        end if;
    end process;

    divFreqCompare <= resize(
                      resize(consigne, 24) * to_unsigned(156250, 24)
                      + to_unsigned(6777216, 24),
                      24
                  );
     -- synchroniseur + détection de front
    process(clk)
    begin
        if rising_edge(clk) then

            -- synchronisation (2 FF)
            A_sync_0 <= signalA;
            A_sync_1 <= A_sync_0;

            B_sync_0 <= signalB;
            B_sync_1 <= B_sync_0;

            -- détection du front montant
            if (A_prev = '0' and A_sync_1 = '1') then
                if B_sync_1 = '0' then
                    consigne <= consigne + 1;
                else
                    consigne <= consigne - 1;
                end if;
            end if;

            A_prev <= A_sync_1;

        end if;
    end process;
    
    led <= std_logic_vector(consigne);
    
    with compteur select
    ------------ Niveau haut -----------
        JB <= "1ZZZZZZZ" when 0,
              "Z1ZZZZZZ" when 1,
              "ZZ1ZZZZZ" when 2,
              "ZZZ1ZZZZ" when 3,
              "ZZZZ1ZZZ" when 4,
              "ZZZZZ1ZZ" when 5,
              "ZZZZZZ1Z" when 6,
              "ZZZZZZZ1" when 7,
    
    ------------ Niveau bas -----------
              "0ZZZZZZZ" when 8,
              "Z0ZZZZZZ" when 9,
              "ZZ0ZZZZZ" when 10,
              "ZZZ0ZZZZ" when 11,
              "ZZZZ0ZZZ" when 12,
              "ZZZZZ0ZZ" when 13,
              "ZZZZZZ0Z" when 14,
              "ZZZZZZZ0" when 15,

    ------------ Niveau bas -----------
              "ZZZZZZ0Z" when 16,
              "ZZZZZ0ZZ" when 17,
              "ZZZZ0ZZZ" when 18,
              "ZZZ0ZZZZ" when 19,
              "ZZ0ZZZZZ" when 20,
              "Z0ZZZZZZ" when 21,
              "0ZZZZZZZ" when 22,

    ------------ Niveau haut -----------
              "ZZZZZZZ1" when 23,
              "ZZZZZZ1Z" when 24,
              "ZZZZZ1ZZ" when 25,
              "ZZZZ1ZZZ" when 26,
              "ZZZ1ZZZZ" when 27,
              "ZZ1ZZZZZ" when 28,
              "Z1ZZZZZZ" when 29,

             (others => 'Z') when others;

    

end Behavioral;
