use clap::Parser;
use serde::Serialize;

#[derive(Parser)]
struct Args {
    #[arg(default_value_t = 3)]
    n: u32,
}

#[derive(Serialize)]
struct Out {
    n: u32,
    square: u32,
}

#[tokio::main]
async fn main() {
    let a = Args::parse();
    let _c = reqwest::Client::new();
    println!("{}", serde_json::to_string(&Out { n: a.n, square: a.n * a.n }).unwrap());
}
