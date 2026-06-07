module vendingmachine(
    input  wire        clk_50M,
    input  wire [2:0]  btn_n,
    input  wire        btn_buy_n,
    input  wire [3:0]  sw_item,
    output reg  [3:0]  led_dispense,
    output reg         led_reject,
    output wire [6:0]  display_balance_u,
    output wire [6:0]  display_balance_t,
    output wire [6:0]  display_change_u,
    output wire [6:0]  display_change_t,
    output wire [6:0]  display_quantity_u,
    output wire [6:0]  display_quantity_t
);

    wire rst = ~btn_n[0];

    // Clock Divider: 50MHz to 10Hz
    reg [24:0] clk_count;
    reg clk_10Hz;

    always @(posedge clk_50M or posedge rst) begin
        if (rst) begin
            clk_count <= 0;
            clk_10Hz  <= 0;
        end else if (clk_count == 2_500_000 - 1) begin
            clk_10Hz  <= ~clk_10Hz;
            clk_count <= 0;
        end else begin
            clk_count <= clk_count + 1;
        end
    end

    // Edge Detection
    reg       buy_prev;
    reg [3:0] sw_prev;

    wire       buy_pulse;
    wire [3:0] sw_pulse;

    always @(posedge clk_10Hz or posedge rst) begin
        if (rst) begin
            buy_prev <= 1'b1;
            sw_prev  <= 4'b0000;
        end else begin
            buy_prev <= btn_buy_n;
            sw_prev  <= sw_item;
        end
    end

    assign buy_pulse   = ~btn_buy_n & buy_prev;
    assign sw_pulse[0] = sw_item[0] & ~sw_prev[0];
    assign sw_pulse[1] = sw_item[1] & ~sw_prev[1];
    assign sw_pulse[2] = sw_item[2] & ~sw_prev[2];
    assign sw_pulse[3] = sw_item[3] & ~sw_prev[3];

    // Internal Registers
    reg [7:0] current_balance;
    reg [7:0] last_change;
    reg [7:0] total_cost;
    reg [5:0] total_quantity;
    reg [3:0] cart_memory;
    reg [3:0] dispense_timer;
    reg [3:0] reject_timer;

    always @(posedge clk_10Hz or posedge rst) begin
        if (rst) begin
            current_balance <= 0;
            last_change     <= 0;
            total_cost      <= 0;
            total_quantity  <= 0;
            cart_memory     <= 4'b0000;
            led_dispense    <= 4'b0000;
            led_reject      <= 0;
            dispense_timer  <= 0;
            reject_timer    <= 0;
        end else begin

            if (dispense_timer > 0) dispense_timer <= dispense_timer - 1;
            else                    led_dispense   <= 4'b0000;

            if (reject_timer > 0) reject_timer <= reject_timer - 1;
            else                  led_reject   <= 0;

            if      (~btn_n[1]) current_balance <= current_balance + 5;
            else if (~btn_n[2]) current_balance <= current_balance + 10;

            if (sw_pulse[0]) begin
                total_cost     <= total_cost + 5;
                total_quantity <= total_quantity + 1;
                cart_memory[0] <= 1'b1;
            end

            if (sw_pulse[1]) begin
                total_cost     <= total_cost + 10;
                total_quantity <= total_quantity + 1;
                cart_memory[1] <= 1'b1;
            end

            if (sw_pulse[2]) begin
                total_cost     <= total_cost + 15;
                total_quantity <= total_quantity + 1;
                cart_memory[2] <= 1'b1;
            end

            if (sw_pulse[3]) begin
                total_cost     <= total_cost + 20;
                total_quantity <= total_quantity + 1;
                cart_memory[3] <= 1'b1;
            end

            if (buy_pulse) begin
                if (total_quantity > 0) begin
                    if (current_balance >= total_cost) begin
                        led_dispense    <= cart_memory;
                        last_change     <= current_balance - total_cost;
                        current_balance <= current_balance - total_cost;
                        total_cost      <= 0;
                        total_quantity  <= 0;
                        cart_memory     <= 4'b0000;
                        dispense_timer  <= 5;
                    end else begin
                        led_reject   <= 1;
                        reject_timer <= 5;
                    end
                end
            end

        end
    end

    // 7-Segment Decoder
    function [6:0] sseg_abcdefg;
        input [3:0] val;
        begin
            case (val)
                4'd0: sseg_abcdefg = 7'b0000001;
                4'd1: sseg_abcdefg = 7'b1001111;
                4'd2: sseg_abcdefg = 7'b0010010;
                4'd3: sseg_abcdefg = 7'b0000110;
                4'd4: sseg_abcdefg = 7'b1001100;
                4'd5: sseg_abcdefg = 7'b0100100;
                4'd6: sseg_abcdefg = 7'b0100000;
                4'd7: sseg_abcdefg = 7'b0001111;
                4'd8: sseg_abcdefg = 7'b0000000;
                4'd9: sseg_abcdefg = 7'b0000100;
                default: sseg_abcdefg = 7'b1111111;
            endcase
        end
    endfunction

    assign display_balance_u   = sseg_abcdefg(current_balance % 10);
    assign display_balance_t   = sseg_abcdefg(current_balance / 10);
    assign display_change_u    = sseg_abcdefg(last_change % 10);
    assign display_change_t    = sseg_abcdefg(last_change / 10);
    assign display_quantity_u  = sseg_abcdefg(total_quantity % 10);
    assign display_quantity_t  = sseg_abcdefg(total_quantity / 10);

endmodule
