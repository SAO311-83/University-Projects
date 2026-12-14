#include <iostream>
#include <map>
#include <vector>
#include <string>
#include <sstream>
#include <fstream>

using namespace std;

struct student {
    int id;
    string name;
    int friend_id, enemy_id;
    int table_id;
    bool queue_status;
};
struct table {
    int id, x, y, capacity;
    string type;
    vector<string> sitting_students;
    vector<string> queue_students;
};

void tableFileReader(string path, map<int, table> &tables) {
    ifstream tableFile(path);

    if (!tableFile.is_open()) {
        cout << "Could not open the file." << endl;
        return;
    }

    string dataline;
    getline(tableFile, dataline);
    while (getline(tableFile, dataline)) {
        stringstream data(dataline);

        int x, y, id, capacity;
        string type;
        char coma;
        data >> id >> coma >> x >> coma >> y >> coma >> capacity >> coma >> type;
        tables[id].id = id;
        tables[id].x = x;
        tables[id].y = y;
        tables[id].capacity = capacity;
        tables[id].type = type;
    }
    tableFile.close();
}
void studentsFileReder(string path, map<int, student> &students) {
    ifstream studentFile(path);

    if (!studentFile.is_open()) {
        cout << "Could not open the file." << endl;
        return;
    }
    string dataline;
    getline(studentFile, dataline);
    while (getline(studentFile, dataline)) {
        stringstream data(dataline);

        int id, friend_id, enemy_id;
        string name;
        char coma;

        data >> id >> coma;
        getline(data, name, ',');
        data >> friend_id >> coma >> enemy_id;
        students[id].id = id;
        students[id].name = name;
        students[id].friend_id = friend_id;
        students[id].enemy_id = enemy_id;
        students[id].table_id = -1;
        students[id].queue_status = 0;
    }
    studentFile.close();
}

void showTableInfo(int id, map<int, table> &tables) {
    int remain_capacity = tables[id].capacity - tables[id].sitting_students.size();
    cout << "Table ID: " << id << endl;
    cout << "People at the table: ";
    sort(tables[id].sitting_students.begin(), tables[id].sitting_students.end());
    int i = 1;
    for (auto name : tables[id].sitting_students) {
        if (i == tables[id].sitting_students.size())
            cout << name;
        else
            cout << name << ", ";
        i++;
    }
    cout << endl;
    cout << "Table remaining capacity: " << remain_capacity << endl;
    cout << "Waiting queue length: " << tables[id].queue_students.size() << endl;
}

void tableScore(int id, vector<pair<int, int>> &score, map<int, table> tables,
                map<int, student> &students) {

    int enemyId = students[id].enemy_id;
    int enemy_tableId = students[enemyId].table_id;
    int enemy_x_table = tables[enemy_tableId].x;
    int enemy_y_table = tables[enemy_tableId].y;

    int friendId = students[id].friend_id;
    int friend_tableId = students[friendId].table_id;
    int friend_x_table = tables[friend_tableId].x;
    int friend_y_table = tables[friend_tableId].y;

    for (auto t : tables) {
        if (t.first == -1)
            continue;
        int tscore = 0;
        int enemyDis = 0;
        int frienfDis = 0;
        if (enemy_tableId != -1)
            enemyDis = abs(t.second.x - enemy_x_table) + abs(t.second.y - enemy_y_table);
        if (friend_tableId != -1)
            frienfDis = abs(t.second.x - friend_x_table) + abs(t.second.y - friend_y_table);
        tscore = enemyDis - frienfDis;
        if (t.second.type == "window")
            tscore += 6;
        else if (t.second.type == "door")
            tscore += 4;
        else if (t.second.type == "middle")
            tscore += 2;
        score.push_back(make_pair(t.first, tscore));
        // if(id == 44)
        //   cout << "tscore: " << tscore << " tableid: " << t.first << " enemytID: " <<
        //   enemy_tableId << " fti" << friend_tableId << endl;
    }
    sort(score.begin(), score.end(),
         [](const pair<int, int> &a, const pair<int, int> &b) { return a.second > b.second; });
}
void enterStudent(int id, map<int, table> &tables, map<int, student> &students) {
    vector<pair<int, int>> highScoreTables;
    tableScore(id, highScoreTables, tables, students);
    for (auto t : highScoreTables) {
        cout << "Table " << t.first << ": ";
        cout << tables[t.first].capacity - tables[t.first].sitting_students.size();
        cout << " " << tables[t.first].queue_students.size() << endl;
    }
}
void exitStudent(int id, map<int, table> &tables, map<int, student> &students) {
    int tableId = students[id].table_id;
    int friend_id = students[id].friend_id;
    students[id].table_id = -1;
    tables[tableId].sitting_students.erase(remove(tables[tableId].sitting_students.begin(),
                                                  tables[tableId].sitting_students.end(),
                                                  students[id].name),
                                           tables[tableId].sitting_students.end());
    if (students[friend_id].queue_status && students[friend_id].table_id == tableId) {
        students[friend_id].queue_status = 0;
        tables[tableId].sitting_students.push_back(students[friend_id].name);
        tables[tableId].queue_students.erase(remove(tables[tableId].queue_students.begin(),
                                                    tables[tableId].queue_students.end(),
                                                    students[friend_id].name),
                                             tables[tableId].queue_students.end());
    } else if (tables[tableId].queue_students.size() != 0) {
        for (auto student : students) {
            if (student.second.name == tables[tableId].queue_students[0])
                students[student.second.id].queue_status = 0;
        }
        tables[tableId].sitting_students.push_back(tables[tableId].queue_students[0]);
        tables[tableId].queue_students.erase(tables[tableId].queue_students.begin());
    }
    cout << students[id].name << " exits!" << endl;
}
void print_queue_reseve(string name, int table_id) {
    cout << name << " enters the waiting queue of table " << table_id << endl;
}
void print_sit_reserve(string name, int table_id) {
    cout << name << " sits at table " << table_id << endl;
}
void reserveTableDefault(int student_id, map<int, table> &tables, map<int, student> &students) {
    vector<pair<int, int>> highScoreTables;
    tableScore(student_id, highScoreTables, tables, students);
    int bestTableId = highScoreTables[0].first;
    if (tables[bestTableId].capacity == tables[bestTableId].sitting_students.size()) {
        tables[bestTableId].queue_students.push_back(students[student_id].name);
        students[student_id].queue_status = 1;
        print_queue_reseve(students[student_id].name, bestTableId);
        return;
    }
    students[student_id].table_id = bestTableId;
    tables[bestTableId].sitting_students.push_back(students[student_id].name);
    print_sit_reserve(students[student_id].name, bestTableId);
}
void reserveTableWanted(int student_id, int table_id, map<int, table> &tables,
                        map<int, student> &students) {
    students[student_id].table_id = table_id;
    if (tables[table_id].capacity == tables[table_id].sitting_students.size()) {
        tables[table_id].queue_students.push_back(students[student_id].name);
        students[student_id].queue_status = 1;
        print_queue_reseve(students[student_id].name, table_id);
        return;
    }
    tables[table_id].sitting_students.push_back(students[student_id].name);
    print_sit_reserve(students[student_id].name, table_id);
}
void reserveTable(int student_id, map<int, table> &tables, map<int, student> &students,
                  int table_id = -1) {
    if (table_id == -1)
        reserveTableDefault(student_id, tables, students);
    else
        reserveTableWanted(student_id, table_id, tables, students);
}
void switchStudent(int student_id, map<int, table> &tables, map<int, student> &students) {
    int friend_id = students[student_id].friend_id;
    int table_id = students[student_id].table_id;
    int friend_table_id = students[friend_id].table_id;
    tables[friend_table_id].sitting_students.erase(
        remove(tables[friend_table_id].sitting_students.begin(),
               tables[friend_table_id].sitting_students.end(), students[friend_id].name),
        tables[friend_table_id].sitting_students.end());
    tables[table_id].sitting_students.erase(remove(tables[table_id].sitting_students.begin(),
                                                   tables[table_id].sitting_students.end(),
                                                   students[student_id].name),
                                            tables[table_id].sitting_students.end());
    tables[table_id].sitting_students.push_back(students[friend_id].name);
    tables[friend_table_id].sitting_students.push_back(students[student_id].name);
    students[student_id].table_id = friend_table_id;
    students[friend_id].table_id = table_id;
    cout << students[student_id].name << " switches seats with " << students[friend_id].name << "!"
         << endl;
}
vector<int> get_input() {
    vector<int> data_vector;
    string input_datas;
    getline(cin, input_datas);
    stringstream data(input_datas);
    int x;
    while (data >> x)
        data_vector.push_back(x);
    return data_vector;
}
void run_the_program(map<int, table> &tables, map<int, student> &students) {
    string data_type;
    while (cin >> data_type) {
        int table_id, student_id;
        vector<int> id_data = get_input();
        if (data_type == "show_table_info") {
            table_id = id_data[0];
            showTableInfo(table_id, tables);
        } else if (data_type == "enter") {
            student_id = id_data[0];
            enterStudent(student_id, tables, students);
        } else if (data_type == "reserve_table") {
            student_id = id_data[0];
            if (id_data.size() == 1)
                reserveTable(student_id, tables, students);
            else if (id_data.size() == 2) {
                table_id = id_data[1];
                reserveTable(student_id, tables, students, table_id);
            }
        } else if (data_type == "exit") {
            student_id = id_data[0];
            exitStudent(student_id, tables, students);
        } else if (data_type == "switch") {
            student_id = id_data[0];
            switchStudent(student_id, tables, students);
        }
    }
}
int main(int argc, char *argv[]) {
    map<int, student> students;
    map<int, table> tables;

    tableFileReader(argv[1], tables);
    studentsFileReder(argv[2], students);
    run_the_program(tables, students);
    return 0;
}
