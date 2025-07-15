/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//  File Name   :: rtl.sv                                                                                                                                                                    //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
//  INPUTS      :: stream1_i ,stream2_i ,clk_i                                                                                                                                                  //
//  OUTPUT      :: stream_o ,alligned_o                                                                                                                                                         //
//  Description :: The Design should monitor i_stream1 and i_stream2 continuosly For 'hA. When A appers on both Stream, The design Should concatinating .                                       //
//                 The stream that detect A first will be placed on LSB of o_stream.                                                                                                            //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
//                                                                                                                                                                                              //
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

module rtl #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 100
) (
    input            clk_i,
    input            reset_i,
    input      [3:0] stream1_i,
    input      [3:0] stream2_i,
    output reg       aligned_o,
    output reg [7:0] stream_o
);

  logic [WIDTH-1:0] mem_stream1[0:DEPTH-1];
  logic [WIDTH-1:0] mem_stream2[0:DEPTH-1];

  reg [3:0] count_stream1;
  reg [3:0] count_stream2;
  reg [3:0] index_value;
  reg stream1_detect_bit;
  reg stream2_detect_bit;

  always @(posedge clk_i) begin
    //                                Reset state
    if (reset_i) begin
      index_value        <= 0;
      count_stream1      <= 0;
      count_stream2      <= 0;
      stream1_detect_bit <= 0;
      stream2_detect_bit <= 0;
      aligned_o          <= 0;
      for (int i = 0; i < DEPTH; i++) begin
        mem_stream1[i] <= 0;
        mem_stream2[i] <= 0;
      end
    end  //                                Reset Realased
    else begin
      // Stream 1 and stream 2 starts finding 'hA in inputs streams !!!
      if (stream1_i == 'hA) begin
        stream1_detect_bit <= 1;
      end
      if (stream2_i == 'hA) begin
        stream2_detect_bit <= 1;
      end
      if (stream1_detect_bit) begin
        mem_stream1[count_stream1] <= stream1_i;
        count_stream1 <= count_stream1 + 1;
      end

      if (stream2_detect_bit) begin
        mem_stream2[count_stream2] <= stream2_i;
        count_stream2 <= count_stream2 + 1;
      end
      // Both streams Detected 'hA concatinating
      if (stream1_detect_bit && stream2_detect_bit) begin
        aligned_o <= 1;
        if (count_stream1 < count_stream2) begin
          for (int i = index_value; i < count_stream1; i++) begin
            stream_o <= {mem_stream2[i], mem_stream1[i]};
            index_value <= i;
          end
        end else if (count_stream1 > count_stream2) begin
          for (int i = index_value; i < count_stream2; i++) begin
            stream_o <= {mem_stream1[i], mem_stream2[i]};
            index_value <= i;
          end
        end else begin
          for (int i = index_value; i < count_stream1; i++) begin
            stream_o <= {mem_stream1[i], mem_stream2[i]};
            index_value <= i;
          end
        end
      end else begin
        aligned_o <= 0;
      end
    end
  end
endmodule

