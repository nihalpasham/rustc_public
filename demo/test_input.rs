fn main() {
    let x = 42;
    let y = x + 1;
    println!("Hello, world! {}", y);
}

fn add(a: i32, b: i32) -> i32 {
    a + b
}

fn factorial(n: u32) -> u32 {
    if n <= 1 {
        1
    } else {
        n * factorial(n - 1)
    }
}
