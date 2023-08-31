//this module produces a row computation in the Montgomery Multiplication algorithm in module mont_mult384
//it uses parallel DSPs to calculate all partial products followed by a series of cascaded DSPs to perform the final addition  
module mult384x32(input clk,
                  input ce,
                  input sclr,
                  input  [383:0] a,
                  input  [31:0]  b,
                  input  [415:0] c,
                  output [415:0] result); //result + extra carry

    wire [63:0] p [11:0];
    wire [383:0] A, B;    
    wire carryout;
    
    genvar i;
    generate
    for(i=0; i<12; i=i+1) begin
        madd32 madd32_inst(clk, ce, sclr,
                           a[32*i + 31: i*32],
                           b,
                           c[32*i + 31: i*32],
                           p[i]);        
    end
    
    for(i=1; i<12; i=i+1) begin
        assign A[32*(i-1) + 31 : 32*(i-1)] = p[i-1][63:32]; 
        assign B[32*(i-1) + 31 : 32*(i-1)] = p[i][31:0];
    end
    
    assign A[383:352] = p[11][63:32];
    assign B[383:352] = c[415:384];
    
    endgenerate    
    
    addsub384 add384_inst(clk,
                          ce,
                          sclr,
                          1'b0,
                          A, B,
                          result[415:32],
                          carryout);
    
    assign result[31:0] = p[0][31:0];
    
endmodule
