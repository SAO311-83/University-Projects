#include <iostream>
#include <string>
#include <vector>
#include <sstream>

using namespace std;

struct person {
    int age;
    int givingMoney;
    int getMoney;
};

void readInput(int &n, vector<person> &inputVector, int &oldestIndex) {
    string line;
    getline(cin, line);
    stringstream ss(line);
    ss >> n;
    inputVector.resize(n);
    oldestIndex = 0;
    getline(cin, line);
    stringstream ss1(line);
    for (int i = 0; i < n; i++) {
        ss1 >> inputVector[i].age;
        if (inputVector[i].age > inputVector[oldestIndex].age)
            oldestIndex = i;
    }
    getline(cin, line);
    stringstream ss2(line);
    for (int i = 0; i < n; i++) {
        ss2 >> inputVector[i].givingMoney;
    }
}

int findMostage(int firstPersonId, int lastPersonId, vector<person> family, int mostAgeId, int i) {
    if (i > lastPersonId)
        return mostAgeId;
    if (family[i].age > family[mostAgeId].age)
        mostAgeId = i;
    return findMostage(firstPersonId, lastPersonId, family, mostAgeId, ++i);
}

void addMoney(int mostAgeAt, int mostAgePersonId, vector<person> &family) {
    if (mostAgeAt == -1)
        family[mostAgePersonId].getMoney += family[mostAgePersonId].givingMoney;
    else
        family[mostAgeAt].getMoney += family[mostAgePersonId].givingMoney;
}

void distributeGifts(int firstPersonId, int lastPersonId, int startPersonId,
                     vector<person> &family) {
    if (firstPersonId == lastPersonId) {
        family[firstPersonId].getMoney += family[firstPersonId].givingMoney;
        return;
    } else if (startPersonId == firstPersonId) {
        int mostAgeAtRight =
            findMostage(startPersonId + 1, lastPersonId, family, startPersonId, startPersonId);
        family[mostAgeAtRight].getMoney += family[startPersonId].givingMoney;
        return distributeGifts(startPersonId + 1, lastPersonId, mostAgeAtRight, family);
    } else if (startPersonId == lastPersonId) {
        int mostAgeAtleft =
            findMostage(firstPersonId, startPersonId - 1, family, firstPersonId, firstPersonId);
        family[mostAgeAtleft].getMoney += family[startPersonId].givingMoney;
        return distributeGifts(firstPersonId, startPersonId - 1, mostAgeAtleft, family);
    } else {
        int mostAgeAtRight =
            findMostage(startPersonId + 1, lastPersonId, family, firstPersonId, firstPersonId);
        int mostAgeAtleft =
            findMostage(firstPersonId, startPersonId - 1, family, firstPersonId, firstPersonId);
        family[mostAgeAtRight].getMoney += family[startPersonId].givingMoney / 2;
        family[mostAgeAtleft].getMoney += family[startPersonId].givingMoney / 2;
        distributeGifts(startPersonId + 1, lastPersonId, mostAgeAtRight, family);
        distributeGifts(firstPersonId, startPersonId - 1, mostAgeAtleft, family);
        return;
    }
}

int main() {
    int n, oldestIndex = 0;
    vector<person> inputVector;
    readInput(n, inputVector, oldestIndex);
    distributeGifts(0, n - 1, oldestIndex, inputVector);
    for (int i = 0; i < n; i++)
        cout << inputVector[i].getMoney << " ";
    return 0;
}
