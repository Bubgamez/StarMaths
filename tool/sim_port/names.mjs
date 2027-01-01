// What the app does in its own way instead of taking it from the simulation.
export const ROOTS = '*';
// Names that the app answers itself: see packages/sim_stage/lib/src/host.dart.
export const HOOKS = `SD RO fit pkImg pkPdf pkSave filmAwake`.split(/\s+/);
// Statements at the top of the script that the app has no use for.
export const SKIP = ['new ResizeObserver', 'RO.observe', 'window.claude', "SD('init'"];
