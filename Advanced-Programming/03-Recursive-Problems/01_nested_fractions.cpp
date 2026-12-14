#include <iostream>
#include <string>
#include <vector>
#include <cmath>

using namespace std;

vector<string> createMainString(int n, vector<string> &PrintVector, int i) {
    if (i == 2 * n)
        return PrintVector;
    string formatted = "+\\frac{" + to_string(i) + "}{" + to_string(i + 1) + "}";
    PrintVector.push_back(formatted);
    i++;
    return createMainString(n, PrintVector, i);
}
vector<string> createHelpVector(int n, vector<string> WantedForPrint, vector<string> &helpForPrint,
                                int i) {
    if (i == n)
        return helpForPrint;
    helpForPrint.push_back(to_string(i + n) + WantedForPrint[i]);
    i++;
    return createHelpVector(n, WantedForPrint, helpForPrint, i);
}
vector<string> createLastForPrint(int n, vector<string> helpForPrint, vector<string> &PrintVector,
                                  int i) {
    if (i == n)
        return PrintVector;
    string formatted = "+\\frac{" + helpForPrint[2 * i] + "}{" + helpForPrint[2 * i + 1] + "}";
    PrintVector.push_back(formatted);
    i++;
    return createLastForPrint(n, helpForPrint, PrintVector, i);
}
vector<string> frac(int n, int x = 1) {
    vector<string> PrintVector;
    int last_number = pow(2, x - 1);
    if (n == x && n > 1)
        return createMainString(last_number, PrintVector, last_number);
    else if (n == 1) {
        cout << 1 << endl;
        return PrintVector;
    }

    vector<string> WantedForPrint = frac(n, x + 1);
    vector<string> helpForPrint;
    if (x > 1)
        return createLastForPrint(last_number / 2,
                                  createHelpVector(last_number, WantedForPrint, helpForPrint, 0),
                                  PrintVector, 0);
    else if (x == 1)
        cout << 1 << WantedForPrint[0] << endl;
    return PrintVector;
}

int main() {
    int n;
    cin >> n;
    frac(n);
    return 0;
}
