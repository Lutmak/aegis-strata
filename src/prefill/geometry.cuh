// The prefill engine's compiled geometry, in one place.
//
// Every constant here is derived from `core::kCompiledGeometry`, never restated. These numbers were once
// typed out as literals in eighteen files; when the engine was re-pointed at a new model the kernels moved
// and these did not, and the only thing that caught it was a runtime guard that refused every load. Deriving
// them means a future re-point is a one-line change that either compiles everywhere or fails loudly here.
#pragma once

#include "strata/core/geometry.hpp"
#include "strata/kernels/cpu/expert.hpp"

namespace strata::prefill {

inline constexpr auto kG = strata::core::kCompiledGeometry;

inline constexpr int kEmbd     = (int) kG.n_embd;              // 2048
inline constexpr int kFF       = (int) kG.n_ff;                // 512, one expert's FFN width
inline constexpr int kGxU      = 2 * kFF;                      // gate and up rows, concatenated
inline constexpr int kExperts  = (int) kG.n_expert;            // 256
inline constexpr int kTopK     = (int) kG.n_expert_used;       // 8

inline constexpr int kHC       = (int) kG.hc;                  // 4, hyper-connection streams
inline constexpr int kHcLr     = (int) kG.hc_lr;               // 256
inline constexpr int kHcDim    = kEmbd * kHC;                  // 8192

inline constexpr int kState    = (int) kG.ssm_state_size;      // 128
inline constexpr int kKHeads   = (int) kG.ssm_k_heads;         // 16
inline constexpr int kVHeads   = (int) kG.ssm_v_heads;         // 32
inline constexpr int kConvCh   = (int) kG.ssm_conv_channels;   // 8192
inline constexpr int kValueDim = (int) kG.ssm_value_dim;       // 4096

inline constexpr int kHeads    = (int) kG.n_head;              // 16
inline constexpr int kHeadDim  = (int) kG.head_dim;            // 256
inline constexpr int kQWidth   = kHeads * kHeadDim;            // 4096, the query once its gate is split off
inline constexpr int kQFWidth  = kHeads * 2 * kHeadDim;        // 8192, q_proj's output: a query and a gate per head

// the IQ expert blob's row and scale widths, so a kernel cannot disagree with the layout it reads
using strata::kernels::cpu::ROW_GU;
using strata::kernels::cpu::ROW_D;
using strata::kernels::cpu::SC_GU;
using strata::kernels::cpu::SC_D;

static_assert(kQWidth == kValueDim, "the split query and the GDN value stream share a buffer");
static_assert(kConvCh == 2 * kState * kKHeads + kValueDim, "the GDN conv packs k, v and the value stream");

}  // namespace strata::prefill
