#include <iostream>
#include <string>

using namespace std;

int main() {

    int numb, x;
    string word, op;

    getline(cin, word);
    cin >> numb;
    cin >> op;

    for (int i = 0; i < word.length(); i++) {
        if (int(word[i]) < 97)
            x = 1;
        else
            x = 0;
        if (op == "Encrypt") {
            if (word[i] != ' ') {

                if (word[i] + (numb % 26) > 90 && x)
                    word[i] += (numb % 26) - 26;
                else if (word[i] + (numb % 26) > 122) {
                    word[i] += (numb % 26) - 26;
                } else
                    word[i] += numb % 26;
            }
        } else {
            if (word[i] != ' ') {
                word[i] -= (numb % 26);
                if (word[i] < 65 && x)
                    word[i] += 26;
                else if (word[i] < 97 && x == 0) {
                    word[i] += 26;
                }
            }
        }
    }
    cout << word << endl;

    return 0;
}
