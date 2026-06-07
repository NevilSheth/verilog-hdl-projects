`timescale 1ns/1ps

module vendingmachine_tb;

    reg        clk_50M;
    reg [2:0]  btn_n;
    reg        btn_buy_n;
    reg [3:0]  sw_item;

    wire [3:0] led_dispense;
    wire       led_reject;
    wire [6:0] display_balance_u, display_balance_t;
    wire [6:0] display_change_u,  display_change_t;
    wire [6:0] display_quantity_u, display_quantity_t;

    vendingmachine uut (
        .clk_50M           (clk_50M),
        .btn_n             (btn_n),
        .btn_buy_n         (btn_buy_n),
        .sw_item           (sw_item),
        .led_dispense      (led_dispense),
        .led_reject        (led_reject),
        .display_balance_u (display_balance_u),
        .display_balance_t (display_balance_t),
        .display_change_u  (display_change_u),
        .display_change_t  (display_change_t),
        .display_quantity_u(display_quantity_u),
        .display_quantity_t(display_quantity_t)
    );

    initial clk_50M = 0;
    always #5 clk_50M = ~clk_50M;

    initial force uut.clk_10Hz = 0;
    always #50 force uut.clk_10Hz = ~uut.clk_10Hz;

    `define T 100

    task do_reset;
        begin
            btn_n = 3'b110; btn_buy_n = 1'b1; sw_item = 4'b0000;
            #(`T * 4);
            btn_n = 3'b111;
            #(`T * 4);
        end
    endtask

    task insert_5rs;
        begin
            btn_n[1] = 1'b0; #(`T * 3);
            btn_n[1] = 1'b1; #(`T * 3);
            $display("[%0t] 5Rs inserted | balance = %0d", $time, uut.current_balance);
        end
    endtask

    task insert_10rs;
        begin
            btn_n[2] = 1'b0; #(`T * 3);
            btn_n[2] = 1'b1; #(`T * 3);
            $display("[%0t] 10Rs inserted | balance = %0d", $time, uut.current_balance);
        end
    endtask

    task select_item;
        input [3:0] item;
        begin
            sw_item = item; #(`T * 3);
            sw_item = 4'b0000; #(`T * 3);
            $display("[%0t] item %b selected | cart = %0d", $time, item, uut.total_cost);
        end
    endtask

    task press_buy;
        begin
            btn_buy_n = 1'b0; #(`T * 3);
            btn_buy_n = 1'b1; #(`T * 10);
            $display("[%0t] buy | dispense=%b reject=%b change=%0d",
                     $time, led_dispense, led_reject, uut.last_change);
        end
    endtask

    initial begin
        $dumpfile("vending_machine_tb.vcd");
        $dumpvars(0, vendingmachine_tb);

        btn_n = 3'b111; btn_buy_n = 1'b1; sw_item = 4'b0000;

        $display("\n--- TEST 1: exact balance ---");
        do_reset; insert_10rs; select_item(4'b0010); press_buy;

        $display("\n--- TEST 2: excess balance, expect change ---");
        do_reset; insert_10rs; insert_10rs; select_item(4'b0001); press_buy;

        $display("\n--- TEST 3: insufficient balance, expect reject ---");
        do_reset; insert_5rs; select_item(4'b0100); press_buy;

        $display("\n--- TEST 4: multi-item cart ---");
        do_reset; insert_10rs; insert_10rs; insert_5rs;
        select_item(4'b0001); select_item(4'b0010); press_buy;

        $display("\n--- TEST 5: empty cart ---");
        do_reset; insert_10rs; press_buy;

        #200; $finish;
    end

endmodule
