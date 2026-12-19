`timescale 1ns/1ps
module tb_controller;
    reg reset, enable, input_a, input_b;
    wire out;
    reg [4:0] vec [0:255];
    reg expected;
    integer n, i, pass_cnt, fail_cnt;
    reg [1023:0] vecfile, tag, dumpname;

    controller dut (.reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .out(out));

    initial begin
        if (!$value$plusargs("VEC=%s", vecfile)) vecfile = "vectors/practice.mem";
        if (!$value$plusargs("N=%d",   n))       n = 16;
        if (!$value$plusargs("TAG=%s", tag))     tag = "practice";

        $readmemb(vecfile, vec, 0, n-1);
        $sformat(dumpname, "results/%0s.vcd", tag);
        $dumpfile(dumpname);
        $dumpvars(0, tb_controller);

        pass_cnt = 0; fail_cnt = 0;
        for (i = 0; i < n; i = i + 1) begin
            {reset, enable, input_a, input_b, expected} = vec[i];
            #5;
            if (out === expected) begin
                pass_cnt = pass_cnt + 1;
                $display("CASE %0d,%b,%b,%b,%b,%b,%b,PASS", i+1, reset, enable, input_a, input_b, expected, out);
            end else begin
                fail_cnt = fail_cnt + 1;
                $display("CASE %0d,%b,%b,%b,%b,%b,%b,FAIL", i+1, reset, enable, input_a, input_b, expected, out);
            end
            #5;
        end
        $display("SUMMARY total=%0d pass=%0d fail=%0d", n, pass_cnt, fail_cnt);
        $finish;
    end
endmodule