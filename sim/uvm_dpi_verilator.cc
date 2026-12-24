// UVM C++ helpers for Verilator: the same as UVM's src/dpi/uvm_dpi.cc, but without
// the HDL backdoor files, which have no Verilator version in UVM 2020.3.1.
// Use together with +define+UVM_HDL_NO_DPI.
#ifdef __cplusplus
extern "C" {
#endif

#include <stdlib.h>
#include "uvm_dpi.h"
#include "uvm_common.c"
#include "uvm_regex.cc"
#include "uvm_svcmd_dpi.c"

#ifdef __cplusplus
}
#endif
