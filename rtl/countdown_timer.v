`timescale 1ns/1ps
module countdown_timer (
    input wire clk,
    input wire reset,
    input wire start,
    input wire [3:0] ticks,
    output wire busy,
    output wire done
);
    localparam [1:0] IDLE = 2'd0, COUNT = 2'd1, DONE = 2'd2;
    reg [1:0] state;
    reg [3:0] remaining;

    assign busy = (state == COUNT);
    assign done = (state == DONE);

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            remaining <= 4'd0;
        end else begin
            case (state)
                IDLE: if (start) begin
                    remaining <= ticks;
                    state <= (ticks == 4'd0) ? DONE : COUNT;
                end
                COUNT: begin
                    remaining <= remaining - 4'd1;
                    if (remaining == 4'd1)
                        state <= DONE;
                end
                DONE: state <= IDLE;
                default: begin
                    state <= IDLE;
                    remaining <= 4'd0;
                end
            endcase
        end
    end
endmodule

