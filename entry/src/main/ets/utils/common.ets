import sortItemAble from '../viewsModel/sortItemModel'
import playerItem from "../viewsModel/playerItem"
import {chessItem } from '../viewsModel/chessItem'

//时间转换
export function formatSeconds(totalSeconds: number): string {
  // 验证输入为非负整数
  if (totalSeconds < 0 || !Number.isInteger(totalSeconds)) {
    throw new Error("输入必须是正整数");
  }

  // 计算小时、分钟和秒
  const hours = Math.floor(totalSeconds / 3600);
  const minutes = Math.floor((totalSeconds % 3600) / 60);
  const seconds = totalSeconds % 60;

  // 格式化为两位数（不足两位前面补0）
  const padZero = (num: number): string => num.toString().padStart(2, '0');

  return `${padZero(hours)}:${padZero(minutes)}:${padZero(seconds)}`;
}

//排行榜
export function transformLeaderboard(
  players: playerItem[],
  isCount: boolean,
  speedMode: number
): sortItemAble[] {
  // 1. 确定排序字段和排序方向
  let getValue: (player: playerItem) => number;
  let ascending = false; // 默认降序（数值大的排名高）

  if (isCount) {
    // 总数榜：使用 count 字段，降序排列
    getValue = (player) => player.count;
  } else {
    // 速度榜：根据 speedMode 选择字段，升序排列（数值小的排名高）
    ascending = true;
    switch (speedMode) {
      case 0: // 简单
        getValue = (player) => player.easy;
        break;
      case 1: // 普通
        getValue = (player) => player.common;
        break;
      case 2: // 困难
        getValue = (player) => player.difficult;
        break;
      case 3: // 特难
        getValue = (player) => player.hard;
        break;
      default: // 默认使用总数
        getValue = (player) => player.count;
        ascending = false;
    }
  }

  // 2. 过滤玩家：仅速度榜剔除成绩>1000的用户
  const filteredPlayers = players.filter(player => {
    if (isCount) {
      return true; // 总数榜保留所有玩家
    }
    // 速度榜：检查当前模式成绩是否有效（≤1000）
    const value = getValue(player);
    return value <= 1000;
  });

  // 3. 创建可排序的副本
  const sortedPlayers = [...filteredPlayers];

  // 4. 排序逻辑 - 使用 getValue 函数获取字段值
  sortedPlayers.sort((a, b) => {
    const valueA = getValue(a);
    const valueB = getValue(b);

    // 处理可能出现的NaN/undefined值
    const safeValueA = isNaN(valueA) ? (ascending ? Infinity : -Infinity) : valueA;
    const safeValueB = isNaN(valueB) ? (ascending ? Infinity : -Infinity) : valueB;

    return ascending ? safeValueA - safeValueB : safeValueB - safeValueA;
  });

  // 5. 处理并列排名
  const result: sortItemAble[] = [];
  let currentRank = 1;
  let prevValue: number | null = null;

  sortedPlayers.forEach((player, index) => {
    const currentValue = getValue(player);

    // 检查是否需要更新排名（值与前一个不同）
    if (prevValue !== null && currentValue !== prevValue) {
      currentRank = index + 1;
    }

    // 特殊处理：简单模式下值为0时显示"-"
    let displayGrade: string;
    if (!isCount && speedMode === 0 && currentValue === 0) {
      displayGrade = "-";
    } else {
      displayGrade = currentValue.toString();
    }

    result.push({
      num: currentRank.toString(),
      ID: player.name,
      grade: displayGrade
    });

    // 更新前一个值
    prevValue = currentValue;
  });

  return result;
}

//个人在排行榜的内容
export function getPlayerRankInfo(
  players: playerItem[],
  isCount: boolean,
  speedMode: number,
  playerId: string
): sortItemAble | null {
  // 1. 过滤玩家（速度模式下剔除成绩>1000的玩家）
  const filteredPlayers = players.filter(player => {
    if (isCount) return true; // 总数榜保留所有玩家

    // 速度榜根据模式选择字段
    const value =
      speedMode === 0 ? player.easy :
        speedMode === 1 ? player.common :
          speedMode === 2 ? player.difficult :
          player.hard;

    return value <= 1000; // 只保留有效成绩
  });

  // 2. 排序逻辑
  const sortedPlayers = [...filteredPlayers].sort((a, b) => {
    if (isCount) {
      // 总数榜：按count降序
      return b.count - a.count;
    } else {
      // 速度榜：按当前模式成绩升序
      const valueA =
        speedMode === 0 ? a.easy :
          speedMode === 1 ? a.common :
            speedMode === 2 ? a.difficult :
            a.hard;

      const valueB =
        speedMode === 0 ? b.easy :
          speedMode === 1 ? b.common :
            speedMode === 2 ? b.difficult :
            b.hard;

      return valueA - valueB;
    }
  });

  // 3. 计算排名
  const rankMap = new Map<string, sortItemAble>();
  let currentRank = 1;
  let prevValue: number | null = null;

  sortedPlayers.forEach((player, index) => {
    // 获取当前值
    const currentValue = isCount ? player.count :
      speedMode === 0 ? player.easy :
        speedMode === 1 ? player.common :
          speedMode === 2 ? player.difficult :
          player.hard;

    // 更新排名（值变化时更新）
    if (prevValue !== null && currentValue !== prevValue) {
      currentRank = index + 1;
    }

    // 处理成绩显示
    let displayGrade = currentValue.toString();
    if (!isCount && speedMode === 0 && currentValue === 0) {
      displayGrade = "-";
    }

    // 存储玩家排名信息
    rankMap.set(player.id, {
      num: currentRank.toString(),
      ID: player.name,
      grade: displayGrade
    });

    // 更新前一个值
    prevValue = currentValue;
  });

  // 4. 返回指定玩家的排名信息
  return rankMap.get(playerId) || null;
}

//校验数独
export  function isSudokuComplete(sudokuArray: Array<chessItem>): boolean {
  // 检查数组长度是否为81
  if (sudokuArray.length !== 81) {
    return false;
  }

  // 初始化验证数据结构
  const rows: number[][] = Array(9).fill(0).map(() => []);
  const cols: number[][] = Array(9).fill(0).map(() => []);
  const boxes: number[][] = Array(9).fill(0).map(() => []);

  for (let i = 0; i < 81; i++) {
    const num = sudokuArray[i].content;

    // 检查数字范围（必须是1-9）
    if (num < 1 || num > 9) {
      return false;
    }

    // 计算行列位置
    const row = Math.floor(i / 9);
    const col = i % 9;

    // 计算3×3宫格索引（0-8）
    const boxIndex = Math.floor(row / 3) * 3 + Math.floor(col / 3);

    // 检查行重复
    if (rows[row].includes(num)) return false;
    rows[row].push(num);

    // 检查列重复
    if (cols[col].includes(num)) return false;
    cols[col].push(num);

    // 检查宫格重复
    if (boxes[boxIndex].includes(num)) return false;
    boxes[boxIndex].push(num);
  }

  return true;
}