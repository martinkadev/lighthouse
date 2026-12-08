pub use case_result::CaseResult;
pub use cases::{
    BuilderPendingPayments, Case, EffectiveBalanceUpdates, Eth1DataReset, ExecutionPayloadBidBlock,
    FeatureName, HistoricalRootsUpdate, HistoricalSummariesUpdate, InactivityUpdates,
    JustificationAndFinalization, ParentExecutionPayloadBlock, ParticipationFlagUpdates,
    ParticipationRecordUpdates, PendingBalanceDeposits, PendingConsolidations,
    PendingDepositsChurn, PendingRandaoCommitments, ProposerLookahead, PtcWindow, RandaoBlock,
    RandaoCommitmentRegistrationOperation, RandaoMixesReset, RegistryUpdates, RewardsAndPenalties,
    Slashings, SlashingsReset, SyncCommitteeUpdates, VoluntaryExitChurn, WithdrawalsPayload,
};
pub use decode::log_file_access;
pub use error::Error;
pub use handler::*;
pub use type_name::TypeName;
use types::{ChainSpec, EthSpec, ForkName};

mod bls_setting;
mod case_result;
mod cases;
mod decode;
mod error;
mod handler;
mod results;
mod type_name;

/// Root containing the preset directories of locally generated or downloaded vectors.
pub fn fixture_root() -> std::path::PathBuf {
    std::env::var_os("EIP8321_TEST_VECTORS")
        .map(std::path::PathBuf::from)
        .unwrap_or_else(|| {
            std::path::PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("consensus-spec-tests/tests")
        })
}

pub fn testing_spec<E: EthSpec>(fork_name: ForkName) -> ChainSpec {
    fork_name.make_genesis_spec(E::default_spec())
}
