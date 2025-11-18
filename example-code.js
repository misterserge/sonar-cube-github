// Пример кода для демонстрации анализа SonarQube
// Содержит намеренные проблемы для демонстрации возможностей

function calculateSum(a, b) {
    return a + b;
}

function processData(data) {
    // TODO: добавить валидацию
    var result = [];  // использование var вместо let/const
    
    for (var i = 0; i < data.length; i++) {
        if (data[i] > 0) {
            result.push(data[i] * 2);
        }
    }
    
    return result;
}

// Неиспользуемая функция (dead code)
function unusedFunction() {
    console.log("This is never called");
}

// Функция с когнитивной сложностью
function complexFunction(x, y, z) {
    if (x > 0) {
        if (y > 0) {
            if (z > 0) {
                return x + y + z;
            } else {
                return x + y;
            }
        } else {
            if (z > 0) {
                return x + z;
            } else {
                return x;
            }
        }
    } else {
        return 0;
    }
}

module.exports = {
    calculateSum,
    processData,
    complexFunction
};

