`timescale 1ns/1ps

module countdown_timer_tb;
    reg clk = 0;
    reg reset = 0;
    reg start = 0;
    reg [3:0] ticks = 0;
    wire busy, done;

    countdown_timer dut (
        .clk(clk), .reset(reset), .start(start), .ticks(ticks),
        .busy(busy), .done(done)
    );

    always #5 clk = ~clk;

    task automatic step(
        input bit request, input bit clear, input logic [3:0] delay_ticks,
        input bit expected_busy, input bit expected_done, input string label
    );
        @(negedge clk);
        start = request;
        reset = clear;
        ticks = delay_ticks;
        @(posedge clk);
        #1;
        if ({busy, done} !== {expected_busy, expected_done})
            $fatal(1, "%s at %0t: expected busy/done=%b%b, got %b%b",
                   label, $time, expected_busy, expected_done, busy, done);
    endtask

    task automatic check_countdown(input int n);
        step(1, 0, n[3:0], n != 0, n == 0, $sformatf("N=%0d launch", n));
        for (int elapsed = 1; elapsed <= n; elapsed++)
            step(0, 0, 0, elapsed < n, elapsed == n,
                 $sformatf("N=%0d elapsed=%0d", n, elapsed));
        // A start presented during DONE must be ignored.
        step(1, 0, 7, 0, 0, $sformatf("N=%0d DONE to IDLE", n));
    endtask

    initial begin
        $dumpfile("build/timer.vcd");
        $dumpvars(0, countdown_timer_tb);

        step(1, 1, 3, 0, 0, "Reset overrides start");
        check_countdown(3);
        for (int n = 0; n <= 15; n++)
            check_countdown(n);

        step(1, 0, 3, 1, 0, "Launch before overlapping request");
        step(0, 0, 0, 1, 0, "First counting edge");
        step(1, 0, 15, 1, 0, "Ignore start during COUNT");
        step(0, 0, 0, 0, 1, "Original deadline");
        step(0, 0, 0, 0, 0, "Done pulse clears");

        step(1, 0, 4, 1, 0, "Launch before reset");
        @(negedge clk);
        reset = 1;
        start = 0;
        #1;
        if ({busy, done} !== 2'b10)
            $fatal(1, "Synchronous reset changed outputs before rising edge");
        @(posedge clk);
        #1;
        if ({busy, done} !== 2'b00)
            $fatal(1, "Reset did not clear timer on rising edge");
        repeat (4)
            step(0, 0, 0, 0, 0, "Cancelled timer stays idle");
        check_countdown(1);

        $display("PASS: all 16 countdown values, reset, restart, and overlapping start");
        $finish;
    end
endmodule
