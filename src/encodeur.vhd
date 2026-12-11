----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 30.11.2025 17:29:40
-- Design Name: 
-- Module Name: encodeur - Behavioral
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

entity encodeur is
    Port ( signalA : in STD_LOGIC;
           led     : out STD_LOGIC_VECTOR (5 downto 0);
           signalB : in STD_LOGIC;
           clk     : in std_logic);
end encodeur;

architecture Behavioral of encodeur is
    signal consigne : unsigned(5 downto 0) := (others => '0'); -- sur 6 bits
    
    -- synchronisation A/B
    signal A_sync_0, A_sync_1 : std_logic := '0';
    signal B_sync_0, B_sync_1 : std_logic := '0';

    signal A_prev : std_logic := '0';
begin
    led <= std_logic_vector(consigne);
    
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
end Behavioral;
