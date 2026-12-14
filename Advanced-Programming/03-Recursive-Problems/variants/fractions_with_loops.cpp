#include <iostream>
#include <string>
#include <vector>
#include <cmath>

using namespace std;

vector<string> frac(int n, int x = 1) {
    vector<string> PrintVector;
    int last_number = pow(2, x - 1);
    if (n == x && n > 1) {
        for (int i = last_number; i < last_number * 2; i += 2) {
            string formatted = "+\\frac{" + to_string(i) + "}{" + to_string(i + 1) + "}";
            PrintVector.push_back(formatted);
        }
        return PrintVector;
    } else if (n == 1) {
        cout << 1 << endl;
        return PrintVector;
    }
    vector<string> WantedForPrint = frac(n, x + 1);
    if (x > 1) {
        vector<string> helpForPrint;
        for (int i = 0; i < last_number; i++)
            helpForPrint.push_back(to_string(i + last_number) + WantedForPrint[i]);
        for (int i = 0; i < last_number / 2; i++) {
            string formatted =
                "+\\frac{" + helpForPrint[2 * i] + "}{" + helpForPrint[2 * i + 1] + "}";
            PrintVector.push_back(formatted);
        }
    } else if (x == 1)
        cout << 1 << WantedForPrint[0] << endl;
    return PrintVector;
}

int main() {
    int n;
    cin >> n;
    frac(n);
    return 0;
}
