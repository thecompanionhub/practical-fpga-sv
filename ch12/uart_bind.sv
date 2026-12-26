// uart_bind.sv - attach the UART checkers and coverage.
bind uart_tx uart_tx_props u_props (.*);
bind uart_tx uart_cov      u_cov   (.*);
bind uart_rx uart_rx_props u_props (.*);
